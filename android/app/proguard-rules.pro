# ProGuard rules for Flutter applications.
# See https://developer.android.com/studio/build/shrink-code for more details.
-keep class io.flutter.** { *; }
-dontwarn io.flutter.**
-keep class com.nsb.hellotranslate.** { *; }

# Keep all Flutter classes used by the engine.
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.embedding.** { *; }

# Keep code in generated plugins invoked via reflection or JNI.
-keep class * implements io.flutter.plugin.common.PluginRegistry$PluginRegistrantCallback { *; }
-keep class * implements io.flutter.plugin.common.MethodChannel$MethodCallHandler { *; }
-keep class * implements io.flutter.plugin.common.BinaryMessenger$BinaryMessageHandler { *; }

# --- Rules for Google Play Core (required for --split-per-abi) ---
# Keep classes for Play Store dynamic feature delivery, used by Flutter embedding.
-keep class com.google.android.play.core.splitcompat.** { *; }
-keep class com.google.android.play.core.splitinstall.** { *; }
-keep class com.google.android.play.core.tasks.** { *; }
-dontwarn com.google.android.play.core.**

# --- Rules for active dependencies ---

# Keep classes for google_mlkit_translation and google_mlkit_text_recognition.
-keep class com.google.mlkit.** { *; }
-dontwarn com.google.mlkit.**

# Keep classes for image_picker.
-keep class io.flutter.plugins.imagepicker.** { *; }
-dontwarn io.flutter.plugins.imagepicker.**

# Keep classes for connectivity_plus.
-keep class dev.fluttercommunity.plus.connectivity.** { *; }
-dontwarn dev.fluttercommunity.plus.connectivity.**

# Keep classes for easy_localization.
# easy_localization is mostly Dart-based, but native components may be involved.
-keep class io.flutter.plugins.easylocalization.** { *; }
-dontwarn io.flutter.plugins.easylocalization.**

# Keep classes for translator (GoogleTranslator from translator package).
# The translator package may use HTTP clients or JSON serialization.
-keep class com.google.cloud.translate.** { *; }
-dontwarn com.google.cloud.translate.**
-keep class org.json.** { *; }
-dontwarn org.json.**
-keep class com.google.auth.** { *; }
-dontwarn com.google.auth.**

# Keep classes for cupertino_icons (no native code, typically no ProGuard rules needed).
# No specific rules required, as it's a font asset.

# --- Rules for commented-out dependencies (uncomment if enabled in pubspec.yaml) ---

# Keep classes for webview_flutter.
#-keep class io.flutter.plugins.webviewflutter.** { *; }
#-dontwarn io.flutter.plugins.webviewflutter.**

# Keep classes for share_plus.
#-keep class dev.fluttercommunity.plus.share.** { *; }
#-dontwarn dev.fluttercommunity.plus.share.**

# Keep classes for http.
#-keep class okhttp3.** { *; }
#-dontwarn okhttp3.**

# Keep classes for image.
#-keep class com.luciad.imageio.** { *; }
#-dontwarn com.luciad.imageio.**

# Keep classes for bot_toast.
#-keep class com.codekidlabs.bot_toast.** { *; }
#-dontwarn com.codekidlabs.bot_toast.**

# --- General Android-specific rules ---

# Preserve attributes for better stack traces and debugging in release builds.
-keepattributes SourceFile,LineNumberTable,Signature,Exceptions,InnerClasses,EnclosingMethod

# Keep JavaScript interfaces for WebView if used (e.g., by webview_flutter).
-keepclassmembers class * {
    @android.webkit.JavascriptInterface <methods>;
}

# Keep serialization classes (e.g., for JSON parsing in translator package).
-keepclassmembers class * implements java.io.Serializable {
    private static final java.io.ObjectStreamField[] serialPersistentFields;
    private void writeObject(java.io.ObjectOutputStream);
    private void readObject(java.io.ObjectInputStream);
    java.lang.Object writeReplace();
    java.lang.Object readResolve();
}

# Suppress warnings for missing classes or methods (use cautiously).
-dontwarn **

# Optimize and shrink aggressively, but avoid breaking the app.
-optimizations !code/simplification/arithmetic,!field/*,!class/merging/*
-optimizationpasses 5
-allowaccessmodification