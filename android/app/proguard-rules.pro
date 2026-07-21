# Flutter
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }

# Play Core (referenced by Flutter deferred components — not used but R8 needs them)
-keep class com.google.android.play.core.** { *; }
-dontwarn com.google.android.play.core.**

# Mapbox
-keep class com.mapbox.** { *; }
-dontwarn com.mapbox.**

# Supabase / Ktor / OkHttp
-keep class io.ktor.** { *; }
-dontwarn io.ktor.**
-keep class okhttp3.** { *; }
-dontwarn okhttp3.**

# ML Kit
-keep class com.google.mlkit.** { *; }
-dontwarn com.google.mlkit.**

# Kotlin
-keep class kotlin.** { *; }
-dontwarn kotlin.**
