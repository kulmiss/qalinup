import java.io.FileInputStream
import java.util.Properties

plugins {
    id("com.android.application")
    // START: FlutterFire Configuration
    id("com.google.gms.google-services")
    id("com.google.firebase.crashlytics")
    // END: FlutterFire Configuration
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Upload key for Play (android/key.properties, not in git).
val keyProps = Properties().apply {
    val f = rootProject.file("key.properties")
    if (f.exists()) load(FileInputStream(f))
}
val hasReleaseKey = keyProps.containsKey("storeFile")

// Shrink release builds (smaller app, harder to reverse-engineer).
// Switch: shrinkRelease=true|false in android/gradle.properties.
// If a release build crashes on launch, set it to false and tell us.
val shrinkRelease = (findProperty("shrinkRelease") as String?)?.toBoolean() ?: false

// A Play Store bundle (flutter build appbundle) must be signed with the
// upload key. Without key.properties, stop instead of quietly signing it
// with the debug key. `flutter run --release` / `build apk` still work.
gradle.taskGraph.whenReady {
    // Only the .aab tasks: an APK build also runs "bundleRelease…" helper
    // tasks (bundleReleaseResources, …), which must not trip this.
    val storeBundle = allTasks.any { it.name == "bundleRelease" || it.name.endsWith("ReleaseBundle") }
    if (storeBundle && !hasReleaseKey) {
        throw GradleException(
            "android/key.properties is missing: the Play Store bundle would be " +
                "signed with the debug key. Add key.properties (upload key) and build again."
        )
    }
}

android {
    namespace = "com.kulmis.ilays"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {

        isCoreLibraryDesugaringEnabled = true
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "com.kulmis.ilays"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        // Uses the version code from pubspec.yaml. When using split APKs, 1000 * ABI_VERSION
        // is added automatically by Flutter. (https://developer.android.com/studio/build/configure-apk-splits#configure-APK-versions)
        // You can force using the value of versionCode by specifying the `-P force-version-code-ignoring-abi=true`
        // flag during build.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        create("release") {
            if (hasReleaseKey) {
                keyAlias = keyProps["keyAlias"] as String
                keyPassword = keyProps["keyPassword"] as String
                storeFile = file(keyProps["storeFile"] as String)
                storePassword = keyProps["storePassword"] as String
            }
        }
    }

    buildTypes {
        release {
            // Upload key when key.properties exists; debug key otherwise,
            // so `flutter run --release` still works on other machines.
            // (A store bundle without the upload key is refused above.)
            signingConfig = if (hasReleaseKey) {
                signingConfigs.getByName("release")
            } else {
                signingConfigs.getByName("debug")
            }

            // R8 once stripped WorkManager's database (crash on launch);
            // proguard-rules.pro keeps it now. Turned on/off by shrinkRelease.
            isMinifyEnabled = shrinkRelease
            isShrinkResources = shrinkRelease
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro",
            )
        }
    }
}

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

flutter {
    source = "../.."
}