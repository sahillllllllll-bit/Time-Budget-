package com.example.time_budget

import android.appwidget.AppWidgetManager
import android.content.ComponentName
import android.content.Intent
import android.os.Build
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.engine.FlutterEngineCache
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {

    private val widgetChannel = "com.example.time_budget/widget"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        // Cache so TimerActionReceiver can reach Dart in background
        FlutterEngineCache.getInstance().put(TimerActionReceiver.ENGINE_ID, flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, widgetChannel)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "startWidgetService" -> {
                        val intent = Intent(this, WidgetUpdateService::class.java)
                        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                            startForegroundService(intent)
                        } else {
                            startService(intent)
                        }
                        result.success(null)
                    }
                    "stopWidgetService" -> {
                        stopService(Intent(this, WidgetUpdateService::class.java))
                        result.success(null)
                    }
                    "refreshWidget" -> {
                        // Force redraw all widgets immediately
                        val manager = AppWidgetManager.getInstance(this)
                        val ids = manager.getAppWidgetIds(
                            ComponentName(this, TimeBudgetWidgetProvider::class.java)
                        )
                        for (id in ids) {
                            TimeBudgetWidgetProvider.updateWidget(this, manager, id)
                        }
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
    }
}