package com.example.time_budget

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.graphics.Color
import android.view.View
import android.widget.RemoteViews

class TimeBudgetWidgetProvider : AppWidgetProvider() {

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray
    ) {
        for (id in appWidgetIds) {
            updateWidget(context, appWidgetManager, id)
        }
    }

    companion object {

        // Trigger a full widget refresh from anywhere
        fun triggerUpdate(context: Context) {
            val manager = AppWidgetManager.getInstance(context)
            val ids = manager.getAppWidgetIds(
                ComponentName(context, TimeBudgetWidgetProvider::class.java)
            )
            for (id in ids) {
                updateWidget(context, manager, id)
            }
        }

        fun updateWidget(
            context: Context,
            appWidgetManager: AppWidgetManager,
            widgetId: Int
        ) {
            // Flutter shared_preferences stores keys with "flutter." prefix
            val prefs = context.getSharedPreferences(
                "FlutterSharedPreferences", Context.MODE_PRIVATE
            )

            val isRunning  = prefs.getBoolean("flutter.widget_is_running", false)
            val activeId   = prefs.getString("flutter.widget_active_id", "") ?: ""

            if (isRunning && activeId.isNotEmpty()) {
                showActiveTimer(context, appWidgetManager, widgetId, prefs)
            } else {
                showActivityList(context, appWidgetManager, widgetId, prefs)
            }
        }

        private fun showActiveTimer(
            context: Context,
            appWidgetManager: AppWidgetManager,
            widgetId: Int,
            prefs: SharedPreferences
        ) {
            val name       = prefs.getString("flutter.widget_name",  "Activity") ?: "Activity"
            val emoji      = prefs.getString("flutter.widget_emoji", "⏱") ?: "⏱"
            val time       = prefs.getString("flutter.widget_time",  "--:--") ?: "--:--"
            val isOvertime = prefs.getBoolean("flutter.widget_is_overtime", false)

            val views = RemoteViews(context.packageName, R.layout.widget_active)

            views.setTextViewText(R.id.widget_emoji, emoji)
            views.setTextViewText(R.id.widget_name, name)
            views.setTextViewText(R.id.widget_time, if (isOvertime) "+$time" else time)
            views.setTextColor(
                R.id.widget_time,
                if (isOvertime) Color.parseColor("#FF4F6E") else Color.parseColor("#7C6FFF")
            )
            views.setTextViewText(
                R.id.widget_status,
                if (isOvertime) "⚠ OVERTIME" else "▶ Running"
            )
            views.setTextColor(
                R.id.widget_status,
                if (isOvertime) Color.parseColor("#FF4F6E") else Color.parseColor("#4FFFB0")
            )

            views.setOnClickPendingIntent(R.id.btn_pause,
                makeActionIntent(context, "ACTION_PAUSE", widgetId * 10 + 1))
            views.setOnClickPendingIntent(R.id.btn_stop,
                makeActionIntent(context, "ACTION_STOP", widgetId * 10 + 2))
            // Root tap opens app
            views.setOnClickPendingIntent(R.id.widget_root,
                makeOpenAppIntent(context, widgetId))

            appWidgetManager.updateAppWidget(widgetId, views)
        }

        private fun showActivityList(
            context: Context,
            appWidgetManager: AppWidgetManager,
            widgetId: Int,
            prefs: SharedPreferences
        ) {
            val count = prefs.getInt("flutter.widget_activity_count", 0)
            val views = RemoteViews(context.packageName, R.layout.widget_list)

            val rowIds  = listOf(R.id.row_0, R.id.row_1, R.id.row_2, R.id.row_3, R.id.row_4, R.id.row_5)
            val nameIds = listOf(R.id.row_0_name, R.id.row_1_name, R.id.row_2_name, R.id.row_3_name, R.id.row_4_name, R.id.row_5_name)
            val timeIds = listOf(R.id.row_0_time, R.id.row_1_time, R.id.row_2_time, R.id.row_3_time, R.id.row_4_time, R.id.row_5_time)
            val btnIds  = listOf(R.id.row_0_play, R.id.row_1_play, R.id.row_2_play, R.id.row_3_play, R.id.row_4_play, R.id.row_5_play)

            val maxRows = minOf(count, 6)

            for (i in 0 until 6) {
                if (i < maxRows) {
                    // Note: keys match widget_service.dart → "widget_act_${i}_*"
                    val id       = prefs.getString("flutter.widget_act_${i}_id",      "") ?: ""
                    val rawName  = prefs.getString("flutter.widget_act_${i}_name",    "Activity") ?: "Activity"
                    val emoji    = prefs.getString("flutter.widget_act_${i}_emoji",   "") ?: ""
                    val time     = prefs.getString("flutter.widget_act_${i}_time",    "--:--") ?: "--:--"
                    val running  = prefs.getBoolean("flutter.widget_act_${i}_running",  false)
                    val overtime = prefs.getBoolean("flutter.widget_act_${i}_overtime", false)

                    views.setViewVisibility(rowIds[i], View.VISIBLE)
                    views.setTextViewText(nameIds[i], "$emoji $rawName")
                    views.setTextViewText(timeIds[i], if (overtime) "+$time" else time)
                    views.setTextColor(
                        timeIds[i],
                        when {
                            overtime -> Color.parseColor("#FF4F6E")
                            running  -> Color.parseColor("#4FFFB0")
                            else     -> Color.parseColor("#F0F0F8")
                        }
                    )

                    val reqCode = widgetId * 100 + i
                    views.setOnClickPendingIntent(
                        btnIds[i],
                        makeActionIntent(context, "PLAY:$id", reqCode)
                    )
                } else {
                    views.setViewVisibility(rowIds[i], View.GONE)
                }
            }

            views.setOnClickPendingIntent(R.id.widget_list_root,
                makeOpenAppIntent(context, widgetId + 5000))

            appWidgetManager.updateAppWidget(widgetId, views)
        }

        private fun makeActionIntent(context: Context, action: String, reqCode: Int): PendingIntent {
            val intent = Intent(context, TimerActionReceiver::class.java).apply {
                putExtra(TimerActionReceiver.EXTRA_ACTION, action)
            }
            return PendingIntent.getBroadcast(
                context, reqCode, intent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )
        }

        private fun makeOpenAppIntent(context: Context, reqCode: Int): PendingIntent {
            val intent = Intent(context, MainActivity::class.java)
            return PendingIntent.getActivity(
                context, reqCode + 9000, intent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )
        }
    }
}