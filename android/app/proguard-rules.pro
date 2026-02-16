# Flutter wrapper
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }

# Keep Hive adapters
-keep class * extends com.hivedb.hive.HiveTypeAdapter { *; }
-keep class * implements com.hivedb.hive.TypeAdapter { *; }

# Keep data models
-keep class com.tastelog.taste_log.models.** { *; }

# General rules
-keepattributes *Annotation*
-keepattributes SourceFile,LineNumberTable
-keep public class * extends java.lang.Exception
