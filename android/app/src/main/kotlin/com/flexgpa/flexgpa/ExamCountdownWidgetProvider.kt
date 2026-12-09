package com.flexgpa.flexgpa

import android.appwidget.AppWidgetManager
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.content.res.Configuration
import android.graphics.Color
import android.net.Uri
import android.os.Bundle
import android.view.View
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetPlugin
import es.antonborri.home_widget.HomeWidgetProvider
import kotlin.math.max

/**
 * Android Home Screen Widget displaying the earliest upcoming exam countdown,
 * room/time info, and target final-exam score synced from FlexGPA.
 */
class ExamCountdownWidgetProvider : HomeWidgetProvider() {

    companion object {
        private const val KEY_STATE = "widget_state"
        private const val KEY_SUBJECT_NAME = "subject_name"
        private const val KEY_EXAM_EPOCH_MS = "exam_epoch_ms"
        private const val KEY_EXAM_DATE_LABEL = "exam_date_label"
        private const val KEY_ROOM_LABEL = "room_label"
        private const val KEY_TARGET_HINT_SHORT = "target_hint_short"
        private const val KEY_TARGET_HINT_COMPACT = "target_hint_compact"
        private const val KEY_UPCOMING_EXTRA_COUNT = "upcoming_extra_count"
        private const val KEY_THEME_MODE = "theme_mode"
        private const val LAUNCH_URI = "flexgpa://exams"
        private const val COMPACT_WIDTH_DP = 210
    }

    override fun onReceive(context: Context, intent: Intent) {
        super.onReceive(context, intent)
        when (intent.action) {
            Intent.ACTION_DATE_CHANGED,
            Intent.ACTION_TIME_CHANGED,
            Intent.ACTION_TIMEZONE_CHANGED,
            Intent.ACTION_BOOT_COMPLETED -> {
                val manager = AppWidgetManager.getInstance(context)
                val component = ComponentName(context, ExamCountdownWidgetProvider::class.java)
                val ids = manager.getAppWidgetIds(component)
                if (ids.isNotEmpty()) {
                    onUpdate(context, manager, ids, HomeWidgetPlugin.getData(context))
                }
            }
        }
    }

    override fun onAppWidgetOptionsChanged(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetId: Int,
        newOptions: Bundle,
    ) {
        super.onAppWidgetOptionsChanged(context, appWidgetManager, appWidgetId, newOptions)
        val widgetData = HomeWidgetPlugin.getData(context)
        updateSingleWidget(context, appWidgetManager, appWidgetId, widgetData, newOptions)
    }

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences,
    ) {
        appWidgetIds.forEach { widgetId ->
            val options = appWidgetManager.getAppWidgetOptions(widgetId)
            updateSingleWidget(context, appWidgetManager, widgetId, widgetData, options)
        }
    }

    private fun updateSingleWidget(
        context: Context,
        appWidgetManager: AppWidgetManager,
        widgetId: Int,
        widgetData: SharedPreferences,
        options: Bundle,
    ) {
        val minWidthDp = options.getInt(AppWidgetManager.OPTION_APPWIDGET_MIN_WIDTH, 250)
        val isCompact = minWidthDp in 1 until COMPACT_WIDTH_DP

        val themeKey = widgetData.getString(KEY_THEME_MODE, "light") ?: "light"
        val isDark = resolveIsDark(context, themeKey)

        val layoutId = if (isCompact) {
            R.layout.widget_exam_countdown_compact
        } else {
            R.layout.widget_exam_countdown
        }

        val views = RemoteViews(context.packageName, layoutId)
        val launchIntent = HomeWidgetLaunchIntent.getActivity(
            context,
            MainActivity::class.java,
            Uri.parse(LAUNCH_URI),
        )
        views.setOnClickPendingIntent(R.id.widget_root, launchIntent)

        // Apply Light / Dark palette
        val bgRes = if (isDark) R.drawable.widget_bg_dark else R.drawable.widget_bg_light
        val pillRes = if (isDark) R.drawable.widget_pill_dark else R.drawable.widget_pill_light
        val accentColor = if (isDark) Color.parseColor("#A78BFA") else Color.parseColor("#4F46E5")
        val primaryText = if (isDark) Color.parseColor("#F8FAFC") else Color.parseColor("#0F172A")
        val secondaryText = if (isDark) Color.parseColor("#94A3B8") else Color.parseColor("#475569")
        val urgentColor = if (isDark) Color.parseColor("#FBBF24") else Color.parseColor("#B45309")

        views.setInt(R.id.widget_root, "setBackgroundResource", bgRes)
        views.setTextColor(R.id.widget_badge_title, accentColor)
        views.setTextColor(R.id.widget_empty_title, primaryText)
        views.setTextColor(R.id.widget_empty_subtitle, secondaryText)

        val state = widgetData.getString(KEY_STATE, "empty") ?: "empty"
        val subjectName = widgetData.getString(KEY_SUBJECT_NAME, "")?.trim().orEmpty()
        val examEpochMs = widgetData.all[KEY_EXAM_EPOCH_MS]?.toString()?.toLongOrNull()

        if (state != "upcoming" || subjectName.isEmpty() || examEpochMs == null) {
            views.setViewVisibility(R.id.widget_upcoming_group, View.GONE)
            views.setViewVisibility(R.id.widget_empty_group, View.VISIBLE)
            if (!isCompact) {
                views.setViewVisibility(R.id.widget_extra_badge, View.GONE)
            }
            if (state == "all_done") {
                views.setTextViewText(R.id.widget_empty_title, "🎉 Đã hoàn thành hết lịch thi!")
                views.setTextViewText(R.id.widget_empty_subtitle, "Chạm để xem hoặc thêm lịch kỳ mới")
            } else {
                views.setTextViewText(R.id.widget_empty_title, "⏰ Chưa có lịch thi sắp tới")
                views.setTextViewText(R.id.widget_empty_subtitle, "Chạm để thêm lịch thi & điểm CK mục tiêu")
            }
            appWidgetManager.updateAppWidget(widgetId, views)
            return
        }

        views.setViewVisibility(R.id.widget_upcoming_group, View.VISIBLE)
        views.setViewVisibility(R.id.widget_empty_group, View.GONE)

        val dateLabel = widgetData.getString(KEY_EXAM_DATE_LABEL, "")?.trim().orEmpty()
        val roomLabel = widgetData.getString(KEY_ROOM_LABEL, "")?.trim().orEmpty()
        val targetShort = widgetData.getString(KEY_TARGET_HINT_SHORT, "")?.trim().orEmpty()
        val targetCompact = widgetData.getString(KEY_TARGET_HINT_COMPACT, "")?.trim().orEmpty()
        val extraCount = widgetData.all[KEY_UPCOMING_EXTRA_COUNT]?.toString()?.toIntOrNull() ?: 0

        val nowMs = System.currentTimeMillis()
        val diffMs = examEpochMs - nowMs
        val isUrgent: Boolean
        val numberText: String
        val unitText: String
        val subText: String

        if (diffMs <= 0L) {
            isUrgent = true
            numberText = "00"
            unitText = "GIỜ G"
            subText = "Đã tới giờ thi!"
        } else {
            val totalMinutes = diffMs / 60_000L
            val totalHours = totalMinutes / 60L
            val days = totalHours / 24L
            val remHours = totalHours % 24L
            val remMinutes = max(1L, totalMinutes % 60L)

            if (days >= 1L) {
                isUrgent = days <= 3L
                numberText = days.toString().padStart(2, '0')
                unitText = "NGÀY"
                subText = "${remHours} giờ nữa"
            } else if (totalHours >= 1L) {
                isUrgent = true
                numberText = totalHours.toString().padStart(2, '0')
                unitText = "GIỜ"
                subText = "${remMinutes} phút nữa"
            } else {
                isUrgent = true
                numberText = remMinutes.toString().padStart(2, '0')
                unitText = "PHÚT"
                subText = "Sắp tới giờ G!"
            }
        }

        val countdownBgRes = when {
            isUrgent && isDark -> R.drawable.widget_countdown_box_urgent_dark
            isUrgent -> R.drawable.widget_countdown_box_urgent_light
            isDark -> R.drawable.widget_countdown_box_dark
            else -> R.drawable.widget_countdown_box_light
        }
        val countdownFg = if (isUrgent) urgentColor else accentColor

        views.setInt(R.id.widget_countdown_box, "setBackgroundResource", countdownBgRes)
        views.setTextViewText(R.id.widget_countdown_number, numberText)
        views.setTextColor(R.id.widget_countdown_number, countdownFg)
        views.setTextViewText(R.id.widget_countdown_unit, unitText)
        views.setTextColor(R.id.widget_countdown_unit, countdownFg)

        views.setTextViewText(R.id.widget_subject_name, subjectName)
        views.setTextColor(R.id.widget_subject_name, primaryText)

        val metaText = when {
            dateLabel.isNotEmpty() && roomLabel.isNotEmpty() && roomLabel != "Phòng chưa xếp" ->
                "$dateLabel • $roomLabel"
            dateLabel.isNotEmpty() -> dateLabel
            else -> roomLabel
        }
        views.setTextViewText(R.id.widget_meta_line, metaText)
        views.setTextColor(R.id.widget_meta_line, secondaryText)

        if (!isCompact) {
            views.setTextViewText(R.id.widget_countdown_sub, subText)
            views.setTextColor(R.id.widget_countdown_sub, secondaryText)

            if (extraCount > 0) {
                views.setViewVisibility(R.id.widget_extra_badge, View.VISIBLE)
                views.setTextViewText(R.id.widget_extra_badge, "+$extraCount môn")
                views.setInt(R.id.widget_extra_badge, "setBackgroundResource", pillRes)
                views.setTextColor(R.id.widget_extra_badge, accentColor)
            } else {
                views.setViewVisibility(R.id.widget_extra_badge, View.GONE)
            }

            if (targetShort.isNotEmpty()) {
                views.setViewVisibility(R.id.widget_target_pill, View.VISIBLE)
                views.setTextViewText(R.id.widget_target_pill, targetShort)
                views.setInt(R.id.widget_target_pill, "setBackgroundResource", pillRes)
                views.setTextColor(R.id.widget_target_pill, accentColor)
            } else {
                views.setViewVisibility(R.id.widget_target_pill, View.GONE)
            }
        } else {
            val compactTargetText = if (targetCompact.isNotEmpty()) "🎯 $targetCompact" else ""
            if (compactTargetText.isNotEmpty()) {
                views.setViewVisibility(R.id.widget_target_pill, View.VISIBLE)
                views.setTextViewText(R.id.widget_target_pill, compactTargetText)
                views.setInt(R.id.widget_target_pill, "setBackgroundResource", pillRes)
                views.setTextColor(R.id.widget_target_pill, accentColor)
            } else {
                views.setViewVisibility(R.id.widget_target_pill, View.GONE)
            }
        }

        appWidgetManager.updateAppWidget(widgetId, views)
    }

    private fun resolveIsDark(context: Context, themeKey: String): Boolean {
        return when (themeKey) {
            "dark" -> true
            "light" -> false
            else -> {
                val nightModeFlags =
                    context.resources.configuration.uiMode and Configuration.UI_MODE_NIGHT_MASK
                nightModeFlags == Configuration.UI_MODE_NIGHT_YES
            }
        }
    }
}
