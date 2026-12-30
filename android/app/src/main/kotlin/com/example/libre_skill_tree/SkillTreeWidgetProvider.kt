package com.example.libre_skill_tree

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.net.Uri
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetBackgroundIntent
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetProvider

class SkillTreeWidgetProvider : HomeWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences,
    ) {
        for (appWidgetId in appWidgetIds) {
            val views = RemoteViews(context.packageName, R.layout.skill_tree_widget)

            val treeName = widgetData.getString("tree_name", "Libre SkillTree") ?: "Libre SkillTree"
            val progress = widgetData.getInt("progress_percent", 0)
            val streak = widgetData.getInt("streak_days", 0)
            val checkedInToday = widgetData.getBoolean("checked_in_today", false)

            views.setTextViewText(R.id.widget_tree_name, treeName)
            views.setTextViewText(R.id.widget_progress_text, "$progress% mastered")
            views.setProgressBar(R.id.widget_progress_bar, 100, progress, false)
            views.setTextViewText(R.id.widget_streak_text, "${streak}d streak")
            views.setTextViewText(
                R.id.widget_checkin_button,
                if (checkedInToday) "Done today" else "Check in",
            )

            val openIntent = HomeWidgetLaunchIntent.getActivity(
                context,
                MainActivity::class.java,
                Uri.parse("libreskilltree://open"),
            )
            views.setOnClickPendingIntent(R.id.widget_root, openIntent)

            val checkInIntent = HomeWidgetBackgroundIntent.getBroadcast(
                context,
                Uri.parse("libreskilltree://checkin"),
            )
            views.setOnClickPendingIntent(R.id.widget_checkin_button, checkInIntent)

            appWidgetManager.updateAppWidget(appWidgetId, views)
        }
    }
}
