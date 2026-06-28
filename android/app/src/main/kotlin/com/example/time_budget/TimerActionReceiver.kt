package com.example.time_budget

import android.appwidget.AppWidgetManager
import android.content.BroadcastReceiver
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.os.Handler
import android.os.Looper
import io.flutter.embedding.engine.FlutterEngineCache
import io.flutter.plugin.common.MethodChannel

class TimerActionReceiver : BroadcastReceiver() {

    companion object {
        const val EXTRA_ACTION = "timer_action"
        const val CHANNEL      = "com.example.time_budget/timer"
        const val ENGINE_ID    = "timer_engine"
    }

    override fun onReceive(context: Context, intent: Intent) {
        val action = intent.getStringExtra(EXTRA_ACTION) ?: return

        val engine = FlutterEngineCache.getInstance().get(ENGINE_ID)
        if (engine != null) {
            Handler(Looper.getMainLooper()).post {
                MethodChannel(engine.dartExecutor.binaryMessenger, CHANNEL)
                    .invokeMethod(action, null)
                // Refresh widget after short delay so Dart has time to update prefs
                Handler(Looper.getMainLooper()).postDelayed({
                    refreshWidgets(context)
                }, 500)
            }
        } else {
            // Flutter not running — handle directly in SharedPreferences
            handleActionDirectly(context, action)
        }
    }

    private fun handleActionDirectly(context: Context, action: String) {
        val prefs  = context.getSharedPreferences("FlutterSharedPreferences", Context.MODE_PRIVATE)
        val editor = prefs.edit()

        when {
            action == "ACTION_PAUSE" || action == "ACTION_STOP" -> {
                editor.putBoolean("flutter.widget_is_running", false)
                editor.putString("flutter.widget_active_id", "")
                val count = prefs.getInt("flutter.widget_activity_count", 0)
                for (i in 0 until count) {
                    editor.putBoolean("flutter.widget_act_${i}_running", false)
                }
                editor.apply()
                refreshWidgets(context)
            }
            action.startsWith("PLAY:") -> {
                val targetId = action.substring(5)
                val count = prefs.getInt("flutter.widget_activity_count", 0)
                for (i in 0 until count) {
                    val id = prefs.getString("flutter.widget_act_${i}_id", "") ?: ""
                    val isTarget = id == targetId
                    editor.putBoolean("flutter.widget_act_${i}_running", isTarget)
                    if (isTarget) {
                        editor.putBoolean("flutter.widget_is_running", true)
                        editor.putString("flutter.widget_active_id", targetId)
                        editor.putString("flutter.widget_name",
                            prefs.getString("flutter.widget_act_${i}_name", "") ?: "")
                        editor.putString("flutter.widget_emoji",
                            prefs.getString("flutter.widget_act_${i}_emoji", "") ?: "")
                        editor.putString("flutter.widget_time",
                            prefs.getString("flutter.widget_act_${i}_time", "") ?: "")
                    }
                }
                editor.apply()
                refreshWidgets(context)
            }
        }
    }

    private fun refreshWidgets(context: Context) {
        val manager = AppWidgetManager.getInstance(context)
        val ids = manager.getAppWidgetIds(
            ComponentName(context, TimeBudgetWidgetProvider::class.java)
        )
        for (id in ids) {
            TimeBudgetWidgetProvider.updateWidget(context, manager, id)
        }
    }
}