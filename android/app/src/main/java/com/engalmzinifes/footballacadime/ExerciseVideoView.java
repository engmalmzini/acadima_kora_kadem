package com.engalmzinifes.footballacadime;

import android.content.Context;
import android.os.Handler;
import android.os.Looper;
import android.view.Gravity;
import android.view.View;
import android.widget.FrameLayout;
import android.widget.VideoView;

import androidx.annotation.NonNull;
import androidx.annotation.Nullable;

import java.io.File;
import java.util.Map;

import io.flutter.plugin.common.BinaryMessenger;
import io.flutter.plugin.common.MethodCall;
import io.flutter.plugin.common.MethodChannel;
import io.flutter.plugin.platform.PlatformView;

/**
 * ظ…ط´ط؛ظ‘ظ„ VideoView ط£طµظ„ظٹ ظٹظ‚ط±ط£ ظ…ظ„ظپ MP4 ظ…ط­ظ„ظٹط§ظ‹ â€” ط£ظƒط«ط± ط«ط¨ط§طھط§ظ‹ ط¹ظ„ظ‰ ظ…ط®طھظ„ظپ ط§ظ„ط£ط¬ظ‡ط²ط©.
 */
final class ExerciseVideoView implements PlatformView, MethodChannel.MethodCallHandler {
    private final FrameLayout container;
    private final VideoView videoView;
    private final MethodChannel channel;
    private final Handler mainHandler = new Handler(Looper.getMainLooper());
    private String currentPath;
    private boolean disposed = false;
    private boolean looping = true;

    ExerciseVideoView(
            @NonNull Context context,
            int viewId,
            @Nullable Map<String, Object> args,
            @NonNull BinaryMessenger messenger
    ) {
        container = new FrameLayout(context);
        container.setBackgroundColor(0xFF000000);
        videoView = new VideoView(context);
        FrameLayout.LayoutParams lp = new FrameLayout.LayoutParams(
                FrameLayout.LayoutParams.MATCH_PARENT,
                FrameLayout.LayoutParams.MATCH_PARENT,
                Gravity.CENTER
        );
        container.addView(videoView, lp);

        channel = new MethodChannel(messenger, "gk/exercise_video_" + viewId);
        channel.setMethodCallHandler(this);

        videoView.setOnPreparedListener(mp -> {
            if (disposed) return;
            try {
                mp.setLooping(looping);
                mp.setVolume(1f, 1f);
                videoView.start();
                channel.invokeMethod("onReady", null);
            } catch (Exception e) {
                channel.invokeMethod("onError", e.getMessage());
            }
        });

        videoView.setOnCompletionListener(mp -> {
            if (disposed) return;
            if (looping) {
                try {
                    videoView.start();
                } catch (Exception ignored) {
                }
            }
        });

        videoView.setOnErrorListener((mp, what, extra) -> {
            if (!disposed) {
                channel.invokeMethod("onError", "MediaPlayer error what=" + what + " extra=" + extra);
            }
            return true;
        });

        if (args != null) {
            Object path = args.get("filePath");
            Object loop = args.get("looping");
            if (loop instanceof Boolean) {
                looping = (Boolean) loop;
            }
            if (path instanceof String && !((String) path).isEmpty()) {
                playPath((String) path);
            }
        }
    }

    private void playPath(String path) {
        currentPath = path;
        File file = new File(path);
        if (!file.exists() || file.length() < 1024) {
            channel.invokeMethod("onError", "File missing or empty: " + path);
            return;
        }
        try {
            videoView.stopPlayback();
        } catch (Exception ignored) {
        }
        // setVideoPath ط£ظƒط«ط± ط«ط¨ط§طھط§ظ‹ ظ…ظ† Uri.fromFile ط¹ظ„ظ‰ Android ط§ظ„ط­ط¯ظٹط«
        videoView.setVideoPath(file.getAbsolutePath());
        videoView.start();
    }

    @Override
    public void onMethodCall(@NonNull MethodCall call, @NonNull MethodChannel.Result result) {
        switch (call.method) {
            case "setSource": {
                String path = call.argument("filePath");
                Boolean loop = call.argument("looping");
                if (loop != null) looping = loop;
                if (path != null) {
                    playPath(path);
                    result.success(true);
                } else {
                    result.error("bad_args", "filePath required", null);
                }
                break;
            }
            case "play":
                try {
                    videoView.start();
                    result.success(true);
                } catch (Exception e) {
                    result.error("play_failed", e.getMessage(), null);
                }
                break;
            case "pause":
                try {
                    videoView.pause();
                    result.success(true);
                } catch (Exception e) {
                    result.error("pause_failed", e.getMessage(), null);
                }
                break;
            case "disposePlayer":
                releasePlayer();
                result.success(true);
                break;
            default:
                result.notImplemented();
                break;
        }
    }

    private void releasePlayer() {
        try {
            videoView.stopPlayback();
            videoView.suspend();
        } catch (Exception ignored) {
        }
    }

    @NonNull
    @Override
    public View getView() {
        return container;
    }

    @Override
    public void dispose() {
        disposed = true;
        channel.setMethodCallHandler(null);
        mainHandler.post(this::releasePlayer);
    }
}

