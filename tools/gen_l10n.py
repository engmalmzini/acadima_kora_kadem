#!/usr/bin/env python3
"""Generate exercise translation maps from exercise_catalog.dart."""
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
catalog = (ROOT / "lib/core/constants/exercise_catalog.dart").read_text(encoding="utf-8")
pattern = re.compile(
    r"'([a-z0-9]+)': _ExerciseMeta\(\s*'((?:\\'|[^'])*)',\s*'((?:\\'|[^'])*)'\s*\)",
    re.DOTALL,
)
matches = pattern.findall(catalog)
print(f"Found {len(matches)} exercises")

# English translations keyed by code (name, description)
EN = {
    "v1": ("General Warm-up", "General warm-up to prepare your body for training and matches. Includes light exercises for major muscle groups."),
    "v2": ("Ball Control Drill", "Improves basic ball control with precision and speed. Helps develop control skills."),
    "v3": ("Light Jog Joint Rotation", "Light jog to mobilize joints and warm muscles to prevent injuries."),
    "v4": ("Right & Left Foot Control", "Improves ball control using both feet. Builds fundamental skills."),
    "v5": ("Left & Right Warm-up", "Strengthens side muscles and improves flexibility and agility both ways."),
    "v6": ("Weak Foot Training", "Strengthens the weaker foot and improves balance using both feet."),
    "v7": ("Speed with Ball", "Combines speed and ball control while running."),
    "v8": ("Reactive Jog Decision Speed", "Focuses on quick decision-making and reactions while jogging."),
    "v9": ("Body Flexibility", "Increases body flexibility and smooth movement. Includes stretching."),
    "v10": ("Dominant Foot Ball Control", "Ball control using your dominant foot."),
    "v11": ("Quick Warm-up", "Fast warm-up to raise body temperature quickly before matches."),
    "v12": ("Heart Rate Boost", "Intensive drill to raise heart rate and fitness quickly."),
    "c1": ("Correct Standing Position", "Learn the correct goalkeeper stance for saves."),
    "c2": ("Advanced Standing Position", "Advanced goalkeeper stance from multiple angles."),
    "c3": ("Quick Reactions", "Improves quick reactions to surprise shots."),
    "c4": ("Handling Pressure", "Training to handle pressure and difficult balls in critical moments."),
    "c5": ("Long Kicks", "Improves long accurate kicks to start counter-attacks."),
    "c6": ("Fast Reactions", "Intensive reaction training for goalkeepers."),
    "c7": ("Crosses Handling", "How to deal with crosses and coming off your line."),
    "c8": ("Correct Ball Reception", "Proper technique for receiving the ball."),
    "c9": ("Ground Ball Reception", "Correct stance for low ground balls."),
    "c10": ("Advanced Quick Reactions", "Advanced reaction training in decisive moments."),
    "d1": ("Defensive Line Organization", "Organize the defensive line and communicate with teammates."),
    "d2": ("Defensive Positioning", "Correct defensive positioning in different situations."),
    "d3": ("Defensive Cover", "Covering and securing depth behind defenders."),
    "d4": ("Accurate Passing", "Accurate passing from the back to build attacks."),
    "d5": ("Ball Retention", "Keeping the ball under pressure."),
    "d6": ("Light Tackle Interception", "Clean ball interception without fouling."),
    "d7": ("Defensive Maneuver to Attack", "Turn defense into counter-attacks quickly."),
    "d8": ("Defensive Headers", "Clearing high balls with headers."),
    "d9": ("Return to Defensive Shape", "Quickly reorganize the line after losing the ball."),
    "d10": ("Forceful Clean Tackles", "Decisive tackles without committing fouls."),
    "m1": ("Possession Drill", "Improves midfield ball retention under pressure."),
    "m2": ("Skilled Ball Control Passing", "High-skill ball control and passing."),
    "m3": ("Multi-player Midfield Control", "Control the ball among several players."),
    "m4": ("Midfield Dribbling", "Dribbling skills in midfield."),
    "m5": ("Dribbling & Tempo Control", "Slow the game tempo when needed."),
    "m6": ("Short Tiki-taka Passes", "Quick short passing combinations."),
    "m7": ("Long Passes to Support Attack", "Accurate long passes to support the attack."),
    "m8": ("No. 10 Full Control", "Advanced control for an attacking midfielder."),
    "m9": ("Quick Rocket Shots", "Powerful accurate shots from outside the box."),
    "m10": ("Midfield Pressing", "Pressing and winning the ball in midfield."),
    "h1": ("Focus After Teammate Pass", "Improve timing and positioning to receive after a pass."),
    "h2": ("Speed & Weak Foot", "Increase striker speed and strengthen the weaker foot."),
    "h3": ("Pressing Readiness", "Ready to press the opponent's defense."),
    "h4": ("Box Dribbling", "Dribbling inside the penalty area."),
    "h5": ("Finishing Drill", "Finishing chances with accuracy."),
    "h6": ("First Touch", "Decisive first touch to shoot or dribble."),
    "h7": ("Crosses Handling", "Deal with crosses and score with headers or body."),
    "h8": ("Shooting Under Pressure", "Finish under defender pressure."),
    "h9": ("Advanced Striker Skills", "Advanced striker techniques to beat defenders."),
    "h10": ("Attacking Positioning", "Correct positioning in attacking areas."),
    "v14": ("Advanced Warm-up", "Extra warm-up to boost fitness and readiness."),
}

out = ROOT / "lib/l10n/_exercise_maps.dart"
lines = ["// GENERATED — do not edit by hand", "class ExerciseTranslationMaps {", "  ExerciseTranslationMaps._();", "  static const arNames = {"]
for code, ar_name, _ in matches:
    ar_name = ar_name.replace("'", "\\'")
    lines.append(f"    '{code}': '{ar_name}',")
lines.append("  };")
lines.append("  static const arDescriptions = {")
for code, _, ar_desc in matches:
    ar_desc = ar_desc.replace("'", "\\'")
    lines.append(f"    '{code}': '{ar_desc}',")
lines.append("  };")
lines.append("  static const enNames = {")
for code, ar_name, ar_desc in matches:
    en = EN.get(code, (ar_name, ar_desc))
    name = en[0].replace("'", "\\'")
    lines.append(f"    '{code}': '{name}',")
lines.append("  };")
lines.append("  static const enDescriptions = {")
for code, ar_name, ar_desc in matches:
    en = EN.get(code, (ar_name, ar_desc))
    desc = en[1].replace("'", "\\'")
    lines.append(f"    '{code}': '{desc}',")
lines.append("  };")
lines.append("}")
out.write_text("\n".join(lines), encoding="utf-8")
print(f"Wrote {out}")
