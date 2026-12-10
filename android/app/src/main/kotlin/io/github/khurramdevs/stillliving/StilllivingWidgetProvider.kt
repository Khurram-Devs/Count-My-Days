package io.github.khurramdevs.stillliving

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.Intent
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetProvider
import java.util.Calendar
import java.util.Locale
import java.util.TimeZone

/**
 * Draws the Stillliving home-screen widget. The widget recomputes the count
 * from the stored birthdate so the daily launcher refresh stays accurate even
 * when the app has not been opened.
 */
class StilllivingWidgetProvider : HomeWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: android.content.SharedPreferences,
    ) {
        val ready = widgetData.getBoolean("widget_ready", false)
        val birthdate = widgetData.getString("birthdate", null)
        val horizon = widgetData.getInt("horizon_years", 75)
        val fallbackDays = widgetData.getInt("days_remaining", 0)
        val fallbackPercent = widgetData.getInt("percent_lived", 0)
        val stats = compute(birthdate, horizon)

        for (appWidgetId in appWidgetIds) {
            val views = RemoteViews(context.packageName, R.layout.stillliving_widget)
            if (stats == null) {
                views.setTextViewText(R.id.widget_days, "—")
                views.setTextViewText(
                    R.id.widget_caption,
                    if (ready) "Set your birthdate in Stillliving" else "Open Stillliving to begin",
                )
                views.setTextViewText(
                    R.id.widget_footer,
                    if (ready) "STILL HERE" else "A QUIET LIFE CALENDAR",
                )
                views.setProgressBar(R.id.widget_progress, 100, 0, false)
            } else {
                views.setTextViewText(
                    R.id.widget_days,
                    String.format(Locale.getDefault(), "%,d", stats.daysRemaining),
                )
                views.setTextViewText(
                    R.id.widget_caption,
                    "days left on a $horizon-year horizon",
                )
                views.setTextViewText(
                    R.id.widget_footer,
                    String.format(Locale.getDefault(), "%d%% LIVED", stats.percent),
                )
                views.setProgressBar(
                    R.id.widget_progress,
                    100,
                    stats.percent,
                    false,
                )
            }

            if (stats == null && fallbackDays > 0) {
                // The saved values can still give a useful number if the
                // birthdate has not been written yet.
                views.setTextViewText(
                    R.id.widget_days,
                    String.format(Locale.getDefault(), "%,d", fallbackDays),
                )
                views.setTextViewText(R.id.widget_caption, "days left")
                views.setProgressBar(
                    R.id.widget_progress,
                    100,
                    fallbackPercent,
                    false,
                )
                views.setTextViewText(
                    R.id.widget_footer,
                    String.format(Locale.getDefault(), "%d%% LIVED", fallbackPercent),
                )
            }

            val intent = Intent(context, MainActivity::class.java)
            val pendingIntent = PendingIntent.getActivity(
                context,
                0,
                intent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
            )
            views.setOnClickPendingIntent(R.id.widget_root, pendingIntent)
            appWidgetManager.updateAppWidget(appWidgetId, views)
        }
    }

    private fun compute(birthdate: String?, horizon: Int): Stats? {
        if (birthdate.isNullOrBlank() || horizon <= 0) {
            return null
        }
        return try {
            val birth = parseUtcDate(birthdate) ?: return null
            val localNow = Calendar.getInstance()
            val today = utcDate(
                localNow.get(Calendar.YEAR),
                localNow.get(Calendar.MONTH) + 1,
                localNow.get(Calendar.DAY_OF_MONTH),
            )
            val end = (birth.clone() as Calendar).apply {
                add(Calendar.YEAR, horizon)
            }
            val totalDays = daysBetween(birth, end)
            if (totalDays <= 0) {
                return null
            }
            val lived = daysBetween(birth, today).coerceIn(0, totalDays)
            val remaining = totalDays - lived
            val percent = ((lived * 100) / totalDays).toInt().coerceIn(0, 100)
            Stats(remaining, percent)
        } catch (_: Exception) {
            null
        }
    }

    private fun parseUtcDate(value: String): Calendar? {
        val parts = value.split("-")
        if (parts.size != 3) {
            return null
        }
        val year = parts[0].toIntOrNull() ?: return null
        val month = parts[1].toIntOrNull() ?: return null
        val day = parts[2].toIntOrNull() ?: return null
        if (month !in 1..12 || day !in 1..31) {
            return null
        }
        return utcDate(year, month, day)
    }

    private fun utcDate(year: Int, month: Int, day: Int): Calendar {
        return Calendar.getInstance(TimeZone.getTimeZone("UTC")).apply {
            clear()
            set(year, month - 1, day)
        }
    }

    private fun daysBetween(start: Calendar, end: Calendar): Long {
        val startMillis = start.timeInMillis
        val endMillis = end.timeInMillis
        return (endMillis - startMillis) / 86_400_000L
    }

    private data class Stats(val daysRemaining: Long, val percent: Int)
}
