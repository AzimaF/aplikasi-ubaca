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
                val streak = widgetData.getInt("streak_days", 0)
                val stars = widgetData.getInt("total_stars", 0)
                val status = widgetData.getString("streak_status", "Yuk belajar hari ini!")

                setTextViewText(R.id.tv_streak_count, "$streak Hari")
                setTextViewText(R.id.tv_stars_count, "⭐ $stars Bintang")
                setTextViewText(R.id.tv_streak_status, status)
            }
            appWidgetManager.updateAppWidget(widgetId, views)
        }
    }
}
