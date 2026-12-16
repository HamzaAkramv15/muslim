package com.example.muslim

import android.app.AlarmManager
import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.text.format.DateFormat
import android.widget.RemoteViews
import org.json.JSONObject
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale
import java.util.TimeZone

/**
 * Home-screen widget: the next prayer and today's five times. The app (Dart)
 * writes the times for three days as JSON into its shared preferences
 * (key flutter.widget.v1); this class only reads and draws them, so it works
 * offline and without starting Flutter. It re-draws every 30 minutes, when the
 * clock or time zone changes, after a reboot, and at the next prayer time.
 */
class PrayerWidgetProvider : AppWidgetProvider() {

    override fun onUpdate(context: Context, manager: AppWidgetManager, ids: IntArray) {
        for (id in ids) manager.updateAppWidget(id, render(context))
        scheduleNext(context)
    }

    override fun onReceive(context: Context, intent: Intent) {
        super.onReceive(context, intent)
        when (intent.action) {
            ACTION_TICK, Intent.ACTION_TIME_CHANGED, Intent.ACTION_TIMEZONE_CHANGED,
            Intent.ACTION_BOOT_COMPLETED, Intent.ACTION_MY_PACKAGE_REPLACED -> refreshAll(context)
        }
    }

    companion object {
        const val ACTION_TICK = "com.example.muslim.WIDGET_TICK"
        private val PRAYERS = listOf("fajr", "dhuhr", "asr", "maghrib", "isha")
        private val CELL_NAME = intArrayOf(R.id.cell0_name, R.id.cell1_name, R.id.cell2_name, R.id.cell3_name, R.id.cell4_name)
        private val CELL_TIME = intArrayOf(R.id.cell0_time, R.id.cell1_time, R.id.cell2_time, R.id.cell3_time, R.id.cell4_time)
        private val CELL = intArrayOf(R.id.cell0, R.id.cell1, R.id.cell2, R.id.cell3, R.id.cell4)

        fun refreshAll(context: Context) {
            val manager = AppWidgetManager.getInstance(context)
            val ids = manager.getAppWidgetIds(ComponentName(context, PrayerWidgetProvider::class.java))
            for (id in ids) manager.updateAppWidget(id, render(context))
            if (ids.isNotEmpty()) scheduleNext(context)
        }

        private fun data(context: Context): JSONObject? {
            val prefs = context.getSharedPreferences("FlutterSharedPreferences", Context.MODE_PRIVATE)
            val raw = prefs.getString("flutter.widget.v1", null) ?: return null
            return try { JSONObject(raw) } catch (e: Exception) { null }
        }

        /** All five prayers of the saved days as (name, utcMillis, offsetMillis), in time order. */
        private fun slots(json: JSONObject): List<Triple<String, Long, Long>> {
            val out = ArrayList<Triple<String, Long, Long>>()
            val days = json.getJSONArray("days")
            for (d in 0 until days.length()) {
                val day = days.getJSONObject(d)
                for (p in PRAYERS) {
                    val pair = day.optJSONArray(p) ?: continue
                    out.add(Triple(p, pair.getLong(0), pair.getLong(1)))
                }
            }
            return out.sortedBy { it.second }
        }

        private fun clock(context: Context, utc: Long, offset: Long): String {
            val pattern = if (DateFormat.is24HourFormat(context)) "HH:mm" else "h:mm"
            val f = SimpleDateFormat(pattern, Locale.US)
            f.timeZone = TimeZone.getTimeZone("UTC")
            return f.format(Date(utc + offset))
        }

        private fun nextSlot(json: JSONObject, now: Long): Triple<String, Long, Long>? =
            slots(json).firstOrNull { it.second > now }

        fun render(context: Context): RemoteViews {
            val views = RemoteViews(context.packageName, R.layout.widget_prayer)
            val open = PendingIntent.getActivity(
                context, 0, Intent(context, MainActivity::class.java),
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
            )
            views.setOnClickPendingIntent(R.id.widget_root, open)
            val json = data(context)
            val now = System.currentTimeMillis()
            if (json == null) {
                views.setTextViewText(R.id.widget_next_label, "")
                views.setTextViewText(R.id.widget_next_name, context.getString(R.string.widget_open_app))
                views.setTextViewText(R.id.widget_next_time, "")
                views.setTextViewText(R.id.widget_place, "")
                for (i in 0 until 5) { views.setTextViewText(CELL_NAME[i], ""); views.setTextViewText(CELL_TIME[i], "") }
                return views
            }
            val names = json.getJSONObject("names")
            val next = nextSlot(json, now)
            views.setTextViewText(R.id.widget_place, json.optString("place"))
            views.setTextViewText(R.id.widget_next_label, json.optString("nextLabel", ""))
            if (next != null) {
                views.setTextViewText(R.id.widget_next_name, names.optString(next.first))
                views.setTextViewText(R.id.widget_next_time, clock(context, next.second, next.third))
            } else {
                views.setTextViewText(R.id.widget_next_name, "")
                views.setTextViewText(R.id.widget_next_time, "")
            }
            // Today's row: the first saved day that still has a prayer ahead.
            val days = json.getJSONArray("days")
            var row = days.getJSONObject(0)
            for (d in 0 until days.length()) {
                val day = days.getJSONObject(d)
                val last = day.optJSONArray("isha")
                if (last != null && last.getLong(0) > now) { row = day; break }
            }
            for (i in 0 until 5) {
                val p = PRAYERS[i]
                val pair = row.optJSONArray(p)
                views.setTextViewText(CELL_NAME[i], names.optString(p))
                views.setTextViewText(CELL_TIME[i], if (pair == null) "" else clock(context, pair.getLong(0), pair.getLong(1)))
                val isNext = next != null && pair != null && pair.getLong(0) == next.second
                views.setInt(CELL[i], "setBackgroundResource", if (isNext) R.drawable.widget_chip_bg else 0)
            }
            return views
        }

        /** Re-draw right after the next prayer starts, so the "next" prayer moves on by itself. */
        fun scheduleNext(context: Context) {
            val json = data(context) ?: return
            val next = nextSlot(json, System.currentTimeMillis()) ?: return
            val alarm = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
            val pi = PendingIntent.getBroadcast(
                context, 1,
                Intent(context, PrayerWidgetProvider::class.java).setAction(ACTION_TICK),
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
            )
            val at = next.second + 1000
            try {
                alarm.setExactAndAllowWhileIdle(AlarmManager.RTC, at, pi)
            } catch (e: SecurityException) {
                alarm.setAndAllowWhileIdle(AlarmManager.RTC, at, pi)
            }
        }
    }
}
