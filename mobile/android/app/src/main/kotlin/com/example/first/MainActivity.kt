package com.levart.levart

import android.app.Application
import androidx.annotation.NonNull;

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import com.yandex.mapkit.MapKitFactory;

class MainActivity: FlutterActivity() {
    override fun configureFlutterEngine(@NonNull flutterEngine: FlutterEngine) {
        val apiKey = BuildConfig.YA_MAP_API_KEY
        MapKitFactory.setLocale("ru_RU")
        if (apiKey.isNotBlank()) MapKitFactory.setApiKey(apiKey)
        super.configureFlutterEngine(flutterEngine)
    }
}
