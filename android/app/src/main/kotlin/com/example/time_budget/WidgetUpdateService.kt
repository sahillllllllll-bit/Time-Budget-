package com.example.time_budget

import android.app.Service
import android.appwidget.AppWidgetManager
import android.content.ComponentName
import android.content.Intent
import android.os.Handler
import android.os.IBinder
import android.os.Looper

/**
 * Runs every second while a timer is active.
 * Re-reads SharedPreferences and redraws all widgets.
 * This gives the "live countdown" effect on the home screen.
 */
class WidgetUpdateService : Service() {

    private val handler = Handler(Looper.getMainLooper())
    private var running = false

    private val ticker = object : Runnable {
        override fun run() {
            if (!running) return
            refreshWidgets()
            handler.postDelayed(this, 1000)
        }
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        if (!running) {
            running = true
            handler.post(ticker)
        }
        return START_STICKY
    }

    override fun onDestroy() {
        running = false
        handler.removeCallbacks(ticker)
        // Do one final refresh so widget shows paused state
        refreshWidgets()
        super.onDestroy()
    }

    override fun onBind(intent: Intent?): IBinder? = null

    private fun refreshWidgets() {
        val manager = AppWidgetManager.getInstance(this)
        val ids = manager.getAppWidgetIds(
            ComponentName(this, TimeBudgetWidgetProvider::class.java)
        )
        for (id in ids) {
            TimeBudgetWidgetProvider.updateWidget(this, manager, id)
        }
    }
}