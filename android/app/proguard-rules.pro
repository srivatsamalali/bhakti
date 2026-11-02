# Flutter Embedding & Plugins (Allows R8 to obfuscate internal classes while preserving plugin loader)
-keep class io.flutter.app.FlutterApplication { *; }
-keep class io.flutter.embedding.android.FlutterActivity { *; }
-keep class * implements io.flutter.embedding.engine.plugins.FlutterPlugin { *; }
-keep class * implements io.flutter.plugin.common.PluginRegistry$PluginRegistrantCallback { *; }
-dontwarn io.flutter.embedding.engine.deferredcomponents.**
-dontwarn io.flutter.embedding.android.FlutterPlayStoreSplitApplication
-dontwarn com.google.android.play.core.**
-keep class com.google.android.play.core.appupdate.** { *; }
-keep class com.google.android.play.core.install.** { *; }

# Audio & Background Playback Engine
-keep class com.ryanheise.just_audio.JustAudioPlugin { *; }
-keep class com.ryanheise.audio_service.** { public *; }

# Firebase (AAR consumer rules handle SDK; keep reflection & annotation attributes)
-keepattributes *Annotation*,Signature,InnerClasses,EnclosingMethod
-dontwarn com.google.firebase.**

# Google Mobile Ads
-keep public class com.google.android.gms.ads.** { public *; }
-keep public class com.google.ads.** { public *; }

# Home Widget
-keep class es.antonborri.home_widget.** { *; }

# Flutter Local Notifications & Scheduled Alarms
-keep class com.dexterous.flutterlocalnotifications.** { *; }
-dontwarn com.dexterous.flutterlocalnotifications.**

