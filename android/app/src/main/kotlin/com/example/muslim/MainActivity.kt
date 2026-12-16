package com.example.muslim

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // The app tells the home-screen widget when its data changed.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "muslim/widget")
            .setMethodCallHandler { call, result ->
                if (call.method == "refresh") {
                    PrayerWidgetProvider.refreshAll(applicationContext)
                    result.success(null)
                } else {
                    result.notImplemented()
                }
            }
    }
}
