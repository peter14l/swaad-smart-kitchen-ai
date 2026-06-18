# ProGuard/R8 configurations for ML Kit and dependencies

# Keep all ML Kit classes and prevent obfuscation
-keep class com.google.mlkit.** { *; }

# Suppress warnings for missing ML Kit classes
-dontwarn com.google.mlkit.**
