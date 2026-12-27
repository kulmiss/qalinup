# Release builds are shrunk by R8. These keep rules stop it from
# removing classes that plugins load by reflection (release-only crashes).

# Keep readable stack traces in Crashlytics / Play Console.
-keepattributes SourceFile,LineNumberTable,Signature,*Annotation*,InnerClasses,EnclosingMethod

# THE CRASH: "Failed to create an instance of androidx.work.impl.WorkDatabase".
# WorkManager (pulled in by AdMob/Firebase) builds its Room database by
# reflection; R8 removed the generated WorkDatabase_Impl class.
-keep class * extends androidx.room.RoomDatabase { <init>(); }
-keep class androidx.work.impl.** { *; }
-keep class androidx.room.** { *; }
-keep class androidx.startup.** { *; }
-keep class * implements androidx.startup.Initializer { <init>(); }

# flutter_local_notifications (uses Gson -> "Missing type parameter" crash).
-keep class com.dexterous.** { *; }
-keep class com.google.gson.** { *; }
-keep,allowobfuscation,allowshrinking class com.google.gson.reflect.TypeToken
-keep,allowobfuscation,allowshrinking class * extends com.google.gson.reflect.TypeToken

# Google Sign-In (Credential Manager).
-if class androidx.credentials.CredentialManager
-keep class androidx.credentials.playservices.** { *; }

# Firebase Messaging / Crashlytics.
-keep class io.flutter.plugins.firebase.** { *; }
-keep class com.google.firebase.** { *; }

# AdMob.
-keep class com.google.android.gms.ads.** { *; }
-dontwarn com.google.android.play.core.**

# WorkManager workers are created by class name from its database.
-keep class androidx.work.** { *; }
-keep class * extends androidx.work.ListenableWorker {
    public <init>(android.content.Context, androidx.work.WorkerParameters);
}

# Play Install Referrer (opens shared links after a fresh install).
-keep class com.android.installreferrer.** { *; }

# Play in-app update / review.
-keep class com.google.android.play.core.** { *; }
-keep class com.google.android.play.** { *; }

# Kotlin metadata used by some plugins.
-keep class kotlin.Metadata { *; }
-dontwarn org.jetbrains.annotations.**
