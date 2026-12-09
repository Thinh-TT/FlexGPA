# ==============================================================================
# FlexGPA — ProGuard / R8 Rules for Release Builds (T07.3)
# ==============================================================================

# Flutter Engine & Plugin Wrapper
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }

# flutter_local_notifications & Gson TypeToken reflection rules
-keep class com.dexterous.** { *; }
-keep class com.google.gson.reflect.TypeToken { *; }
-keep class * extends com.google.gson.reflect.TypeToken
-keepattributes Signature, InnerClasses, EnclosingMethod, RuntimeVisibleAnnotations

# SQLite3 / Drift native bindings
-keep class org.sqlite.** { *; }
-dontwarn org.sqlite.**

# Home Screen Widget provider & home_widget plugin (T09)
-keep class com.flexgpa.flexgpa.ExamCountdownWidgetProvider { *; }
-keep class es.antonborri.home_widget.** { *; }
-dontwarn es.antonborri.home_widget.**

# Optional Flutter deferred components Play Core references
-dontwarn com.google.android.play.core.**
