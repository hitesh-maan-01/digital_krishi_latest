# Play Core (Fix R8 missing classes)
-keep class com.google.android.play.core.** { *; }
-dontwarn com.google.android.play.core.**

# Flutter
-keep class io.flutter.** { *; }
-dontwarn io.flutter.**

# Gson / JSON
-keep class org.json.** { *; }
-dontwarn org.json.**