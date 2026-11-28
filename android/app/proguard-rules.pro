# Flutter & AndroidX keep rules
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }

# Keep native bridge classes
-keep class com.layatanahi.store.** { *; }

# Credential Manager & Biometric
-keep class androidx.credentials.** { *; }
-keep class androidx.biometric.** { *; }

# Facebook SDK (kept when configured)
-keep class com.facebook.** { *; }
-dontwarn com.facebook.**

# Flutter Play Store deferred components (not used)
-dontwarn com.google.android.play.core.splitcompat.**
-dontwarn com.google.android.play.core.splitinstall.**
-dontwarn com.google.android.play.core.tasks.**
