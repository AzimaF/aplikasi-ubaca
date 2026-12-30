package com.example.ubaca

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetProvider

class StreakWidgetProvider : HomeWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences
    ) {
        appWidgetIds.forEach { widgetId ->
            val views = RemoteViews(context.packageName, R.layout.streak_widget).apply {
                val streak = widgetData.getString("streak_days_str", null)?.toIntOrNull() ?: 0
                val stars = widgetData.getString("total_stars_str", null)?.toIntOrNull() ?: 0
                val studiedToday = widgetData.getBoolean("studied_today", false)

                val status = when {
                    studiedToday && streak > 0 -> "Hebat!"
                    streak > 0 -> "Ayo belajar!"
                    else -> "Yuk mulai!"
                }

                val mascotDrawable = when {
                    studiedToday && streak > 0 -> R.drawable.ic_ubaca_owl_excited
                    streak > 0 -> R.drawable.ic_ubaca_owl
                    else -> R.drawable.ic_ubaca_owl_crying
                }

                setTextViewText(R.id.tv_streak_count, "🔥 $streak")
                setTextViewText(R.id.tv_stars_count, "⭐ $stars Bintang")
                setTextViewText(R.id.tv_streak_status, status)
                setImageViewResource(R.id.iv_widget_mascot, mascotDrawable)
            }
            appWidgetManager.updateAppWidget(widgetId, views)
        }
    }
}
