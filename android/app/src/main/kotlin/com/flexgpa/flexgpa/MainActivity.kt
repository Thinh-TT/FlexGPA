package com.flexgpa.flexgpa

import android.content.ActivityNotFoundException
import android.content.Intent
import android.provider.CalendarContract
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    companion object {
        private const val CALENDAR_CHANNEL = "com.flexgpa.app/calendar"
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            CALENDAR_CHANNEL
        ).setMethodCallHandler { call, result ->
            if (call.method == "insertEvent") {
                val title = call.argument<String>("title") ?: ""
                val location = call.argument<String>("location") ?: ""
                val description = call.argument<String>("description") ?: ""
                val beginTime = call.argument<Number>("beginTimeMillis")?.toLong()
                val endTime = call.argument<Number>("endTimeMillis")?.toLong()

                val intent = Intent(Intent.ACTION_INSERT).apply {
                    data = CalendarContract.Events.CONTENT_URI
                    putExtra(CalendarContract.Events.TITLE, title)
                    if (location.isNotEmpty()) {
                        putExtra(CalendarContract.Events.EVENT_LOCATION, location)
                    }
                    if (description.isNotEmpty()) {
                        putExtra(CalendarContract.Events.DESCRIPTION, description)
                    }
                    if (beginTime != null) {
                        putExtra(CalendarContract.EXTRA_EVENT_BEGIN_TIME, beginTime)
                    }
                    if (endTime != null) {
                        putExtra(CalendarContract.EXTRA_EVENT_END_TIME, endTime)
                    }
                }

                try {
                    startActivity(intent)
                    result.success(true)
                } catch (_: ActivityNotFoundException) {
                    result.success(false)
                }
            } else {
                result.notImplemented()
            }
        }
    }
}
