package com.sukoon.sukoon_demo;

import android.content.Context;
import android.content.res.AssetFileDescriptor;
import android.graphics.Color;
import android.os.BatteryManager;
import android.os.Build;
import android.os.Bundle;
import android.view.Window;
import android.media.AudioAttributes;
import android.media.SoundPool;


import java.io.IOException;
import java.util.HashMap;
import java.util.Map;

import io.flutter.embedding.android.FlutterActivity;
import io.flutter.embedding.engine.FlutterEngine;
import io.flutter.plugin.common.MethodChannel;

/**
 * Sukoon UI demo host.
 *
 * Implements the `sukoon_ui/battery` channel (SukoonBatteryAwareness)
 * and the `sukoon_ui/sounds` platform channel used by
 * SukoonSounds: plays the bundled original UI sounds with SoundPool.
 * Copy this pattern into your own app to enable Sukoon sounds.
 */
public class MainActivity extends FlutterActivity {
    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        // Sukoon v72 edge-to-edge: content flows behind fully
        // transparent status/navigation bars.
        Window window = getWindow();
        androidx.core.view.WindowCompat.setDecorFitsSystemWindows(window, false);
        window.setStatusBarColor(Color.TRANSPARENT);
        window.setNavigationBarColor(Color.TRANSPARENT);
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            window.setStatusBarContrastEnforced(false);
            window.setNavigationBarContrastEnforced(false);
        }
    }

    private SoundPool soundPool;
    private final Map<String, Integer> soundIds = new HashMap<>();

    @Override
    public void configureFlutterEngine(FlutterEngine flutterEngine) {
        super.configureFlutterEngine(flutterEngine);

        AudioAttributes attrs = new AudioAttributes.Builder()
                .setUsage(AudioAttributes.USAGE_ASSISTANCE_SONIFICATION)
                .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                .build();
        soundPool = new SoundPool.Builder()
                .setMaxStreams(4)
                .setAudioAttributes(attrs)
                .build();

        // Battery level for SukoonBatteryAwareness (adaptive effects).
        new MethodChannel(flutterEngine.getDartExecutor().getBinaryMessenger(),
                "sukoon_ui/battery")
                .setMethodCallHandler((call, result) -> {
                    if (!"getLevel".equals(call.method)) {
                        result.notImplemented();
                        return;
                    }
                    BatteryManager bm = (BatteryManager)
                            getSystemService(Context.BATTERY_SERVICE);
                    int level = bm == null ? -1 : bm.getIntProperty(
                            BatteryManager.BATTERY_PROPERTY_CAPACITY);
                    result.success(level >= 0 ? level : null);
                });

        new MethodChannel(flutterEngine.getDartExecutor().getBinaryMessenger(),
                "sukoon_ui/sounds")
                .setMethodCallHandler((call, result) -> {
                    if (!"play".equals(call.method)) {
                        result.notImplemented();
                        return;
                    }
                    String name = call.argument("name");
                    Double volumeArg = call.argument("volume");
                    float volume = volumeArg == null ? 0.55f : volumeArg.floatValue();
                    if (name == null) {
                        result.error("bad_args", "Missing sound name", null);
                        return;
                    }
                    Integer id = soundIds.get(name);
                    if (id == null) {
                        try {
                            AssetFileDescriptor afd = getAssets().openFd(
                                    "flutter_assets/packages/sukoon_ui/assets/sounds/"
                                            + name + ".wav");
                            id = soundPool.load(afd, 1);
                            soundIds.put(name, id);
                            final int loadedId = id;
                            soundPool.setOnLoadCompleteListener(
                                    (pool, sampleId, status) -> {
                                        if (status == 0 && sampleId == loadedId) {
                                            pool.play(sampleId, volume, volume,
                                                    1, 0, 1.0f);
                                        }
                                    });
                        } catch (IOException e) {
                            result.error("missing_asset", e.getMessage(), null);
                            return;
                        }
                    } else {
                        soundPool.play(id, volume, volume, 1, 0, 1.0f);
                    }
                    result.success(null);
                });
    }

    @Override
    public void onDestroy() {
        if (soundPool != null) {
            soundPool.release();
            soundPool = null;
        }
        super.onDestroy();
    }
}
