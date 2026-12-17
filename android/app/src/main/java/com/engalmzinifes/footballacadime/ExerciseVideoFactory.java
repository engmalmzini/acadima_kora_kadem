package com.engalmzinifes.footballacadime;

import android.content.Context;

import androidx.annotation.NonNull;
import androidx.annotation.Nullable;

import java.util.Map;

import io.flutter.plugin.common.BinaryMessenger;
import io.flutter.plugin.common.StandardMessageCodec;
import io.flutter.plugin.platform.PlatformView;
import io.flutter.plugin.platform.PlatformViewFactory;

final class ExerciseVideoFactory extends PlatformViewFactory {
    private final BinaryMessenger messenger;

    ExerciseVideoFactory(@NonNull BinaryMessenger messenger) {
        super(StandardMessageCodec.INSTANCE);
        this.messenger = messenger;
    }

    @NonNull
    @Override
    @SuppressWarnings("unchecked")
    public PlatformView create(Context context, int viewId, @Nullable Object args) {
        Map<String, Object> params = args instanceof Map ? (Map<String, Object>) args : null;
        return new ExerciseVideoView(context, viewId, params, messenger);
    }
}

