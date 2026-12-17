"""Original academy player rating card — collectible shield, not a licensed game card."""

from __future__ import annotations

from pathlib import Path

from PIL import Image, ImageChops, ImageDraw, ImageFilter, ImageFont

W, H = 900, 1350
OUT = (
    Path(__file__).resolve().parents[1]
    / "assets"
    / "rating_cards"
    / "orbit_gold_preview.png"
)

GOLD = (242, 201, 92, 255)
GOLD_HI = (255, 240, 196, 255)
GOLD_LO = (156, 102, 22, 255)
CYAN = (0, 212, 255, 255)
WHITE = (255, 255, 255, 255)

STATS_L = [("سرعة", "82"), ("تسديد", "78"), ("تمرير", "85")]
STATS_R = [("مراوغة", "80"), ("دفاع", "71"), ("لياقة", "84")]


def reshape_ar(text: str) -> str:
    try:
        import arabic_reshaper
        from bidi.algorithm import get_display

        return get_display(arabic_reshaper.reshape(text))
    except Exception:
        return text


def font(size: int, bold: bool = False) -> ImageFont.FreeTypeFont:
    names = [
        "segoeuib.ttf" if bold else "segoeui.ttf",
        "tahomabd.ttf" if bold else "tahoma.ttf",
        "arialbd.ttf" if bold else "arial.ttf",
    ]
    for name in names:
        path = Path(r"C:\Windows\Fonts") / name
        if path.exists():
            return ImageFont.truetype(str(path), size)
    return ImageFont.load_default()


def bezier(p0, p1, p2, p3, steps=28):
    pts = []
    for i in range(steps + 1):
        t = i / steps
        u = 1 - t
        x = u**3 * p0[0] + 3 * u**2 * t * p1[0] + 3 * u * t**2 * p2[0] + t**3 * p3[0]
        y = u**3 * p0[1] + 3 * u**2 * t * p1[1] + 3 * u * t**2 * p2[1] + t**3 * p3[1]
        pts.append((x, y))
    return pts


def shield_pts(x, y, w, h):
    r = w * 0.10
    left, right, top, bottom = x, x + w, y, y + h
    mid = x + w / 2
    side_end = y + h * 0.56
    pts = []
    pts += bezier((left + r, top + 10), (left + w * 0.30, top - 4), (right - w * 0.30, top - 4), (right - r, top + 10), 18)
    pts += bezier((right - r, top + 10), (right + 4, top + 34), (right + 2, top + 96), (right - 6, side_end), 16)
    pts += bezier((right - 6, side_end), (right - 14, y + h * 0.78), (mid + w * 0.20, bottom - 16), (mid, bottom), 22)
    pts += bezier((mid, bottom), (mid - w * 0.20, bottom - 16), (left + 14, y + h * 0.78), (left + 6, side_end), 22)
    pts += bezier((left + 6, side_end), (left - 2, top + 96), (left - 4, top + 34), (left + r, top + 10), 16)
    return pts


def draw_poly(draw, pts, fill=None, outline=None, width=1):
    draw.polygon(pts, fill=fill)
    if outline:
        draw.line(pts + [pts[0]], fill=outline, width=width, joint="curve")


def clip_to(img: Image.Image, mask: Image.Image) -> Image.Image:
    out = img.copy()
    out.putalpha(ImageChops.multiply(img.split()[-1], mask))
    return out


def main() -> None:
    s = 2
    w, h = W * s, H * s
    canvas = Image.new("RGBA", (w, h), (0, 0, 0, 0))

    pad = 20 * s
    sx, sy = pad, pad
    sw, sh = w - pad * 2, h - pad * 2
    outer = shield_pts(sx, sy, sw, sh)
    mid_rim = shield_pts(sx + 14 * s, sy + 12 * s, sw - 28 * s, sh - 24 * s)
    inner = shield_pts(sx + 28 * s, sy + 24 * s, sw - 56 * s, sh - 48 * s)

    shadow = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    sd = ImageDraw.Draw(shadow)
    draw_poly(sd, [(p[0] + 8 * s, p[1] + 20 * s) for p in outer], fill=(0, 0, 0, 170))
    canvas = Image.alpha_composite(canvas, shadow.filter(ImageFilter.GaussianBlur(20 * s)))

    metal = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    md = ImageDraw.Draw(metal)
    draw_poly(md, outer, fill=GOLD_LO)
    draw_poly(md, mid_rim, fill=GOLD)
    draw_poly(md, inner, fill=(10, 16, 32, 255))
    draw_poly(md, outer, outline=GOLD_HI, width=6 * s)
    canvas = Image.alpha_composite(canvas, metal)

    mask = Image.new("L", (w, h), 0)
    ImageDraw.Draw(mask).polygon(inner, fill=255)

    art = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    ad = ImageDraw.Draw(art)
    draw_poly(ad, inner, fill=(12, 22, 40, 255))
    # soft top light
    light = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    ld = ImageDraw.Draw(light)
    ld.ellipse((sx, sy - 80 * s, sx + sw, sy + sh * 0.55), fill=(40, 70, 110, 90))
    art = Image.alpha_composite(art, light.filter(ImageFilter.GaussianBlur(40 * s)))
    # very soft foil lines
    foil = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    fd = ImageDraw.Draw(foil)
    for i in range(-4, 14):
        x0 = sx + i * 90 * s
        fd.polygon(
            [(x0, sy), (x0 + 18 * s, sy), (x0 - 260 * s, sy + sh), (x0 - 278 * s, sy + sh)],
            fill=(242, 201, 92, 16),
        )
    art = Image.alpha_composite(art, foil)
    canvas = Image.alpha_composite(canvas, clip_to(art, mask))

    # Anonymous athlete block — replaced later by the real photo
    sil = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    sld = ImageDraw.Draw(sil)
    px = sx + sw * 0.60
    py = sy + sh * 0.36
    hr = 128 * s
    sld.ellipse((px - hr, py - hr - 70 * s, px + hr, py + hr - 70 * s), fill=(52, 72, 102, 255))
    sld.polygon(
        [(px - 36 * s, py + 40 * s), (px + 36 * s, py + 40 * s), (px + 48 * s, py + 88 * s), (px - 48 * s, py + 88 * s)],
        fill=(44, 62, 90, 255),
    )
    sld.pieslice(
        (px - 210 * s, py + 40 * s, px + 210 * s, sy + sh * 0.82),
        180,
        0,
        fill=(34, 50, 76, 255),
    )
    canvas = Image.alpha_composite(canvas, clip_to(sil, mask))

    draw = ImageDraw.Draw(canvas)
    ix = sx + 78 * s
    iy = sy + 78 * s
    ovr_f = font(124 * s, bold=True)
    pos_f = font(38 * s, bold=True)
    name_f = font(58 * s, bold=True)
    stat_n = font(36 * s, bold=True)
    stat_l = font(26 * s, bold=True)

    draw.text((ix, iy), "80", font=ovr_f, fill=WHITE)
    draw.text((ix, iy + 138 * s), reshape_ar("وسط"), font=pos_f, fill=GOLD)

    bx, by, br = ix + 52 * s, iy + 250 * s, 40 * s
    draw.ellipse((bx - br, by - br, bx + br, by + br), outline=GOLD, width=5 * s)
    draw.ellipse((bx - 14 * s, by - 14 * s, bx + 14 * s, by + 14 * s), fill=CYAN)

    name = reshape_ar("أحمد")
    nb = draw.textbbox((0, 0), name, font=name_f)
    nx = (w - (nb[2] - nb[0])) / 2
    ny = sy + sh * 0.66
    draw.text((nx, ny), name, font=name_f, fill=WHITE)

    # Bottom stats with fade, clipped
    panel = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    pd = ImageDraw.Draw(panel)
    ptop = sy + sh * 0.72
    for i in range(90 * s):
        a = int(255 * min(1, i / (36 * s)))
        pd.line((0, ptop + i, w, ptop + i), fill=(8, 12, 22, a))
    panel = clip_to(panel, mask)
    canvas = Image.alpha_composite(canvas, panel)
    draw = ImageDraw.Draw(canvas)

    draw.line((sx + 90 * s, ptop + 14 * s, sx + sw - 90 * s, ptop + 14 * s), fill=GOLD, width=3 * s)
    col_l = sx + 100 * s
    col_r = sx + sw * 0.54
    row0 = ptop + 36 * s
    gap = 56 * s

    def stat_row(x, y, label, value):
        draw.text((x, y), value, font=stat_n, fill=WHITE)
        draw.text((x + 82 * s, y + 8 * s), reshape_ar(label), font=stat_l, fill=GOLD)

    for i, (lab, val) in enumerate(STATS_L):
        stat_row(col_l, row0 + i * gap, lab, val)
    for i, (lab, val) in enumerate(STATS_R):
        stat_row(col_r, row0 + i * gap, lab, val)
    draw.line((w / 2, row0 + 8 * s, w / 2, row0 + 2 * gap + 32 * s), fill=(242, 201, 92, 90), width=2 * s)

    out = canvas.resize((W, H), Image.Resampling.LANCZOS)
    OUT.parent.mkdir(parents=True, exist_ok=True)
    out.save(OUT, "PNG")
    print(OUT)


if __name__ == "__main__":
    main()
