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

                // 5 Tier Ekspresi Burung Hantu (0 hingga 368+ hari / setahun penuh!)
                val status = when {
                    streak == 0 -> "Yuk mulai!"
                    !studiedToday -> "Ayo belajar!"
                    streak >= 365 -> "Juara Setahun! 👑"
                    streak >= 100 -> "Legenda! 👑"
                    streak >= 30 -> "On Fire! 🔥"
                    streak >= 7 -> "Keren! 😎"
                    else -> "Hebat!"
                }

                val mascotDrawable = when {
                    streak == 0 -> R.drawable.ic_ubaca_owl_crying
                    !studiedToday -> R.drawable.ic_ubaca_owl
                    streak >= 100 -> R.drawable.ic_ubaca_owl_king
                    streak >= 30 -> R.drawable.ic_ubaca_owl_fire
                    streak >= 7 -> R.drawable.ic_ubaca_owl_cool
                    else -> R.drawable.ic_ubaca_owl_excited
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
