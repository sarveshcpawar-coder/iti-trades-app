import java.util.Properties

plugins {
    id("com.android.application")
    // Crash reports: reads google-services.json and gives each build an id.
    id("com.google.gms.google-services")
    id("com.google.firebase.crashlytics")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// The Play upload key. On GitHub it comes from the repository's secrets; if
// key.properties is missing, release builds fall back to the debug key.
val keyProps = Properties().apply {
    val f = rootProject.file("key.properties")
    if (f.exists()) f.inputStream().use { load(it) }
}

android {
    namespace = "com.kaushalya.iti"
    // The reminder plugin needs 37; go back to flutter.compileSdkVersion when
    // that is as high.
    compileSdk = 37
    ndkVersion = flutter.ndkVersion

    compileOptions {
        // The reminder plugin uses newer Java dates than old phones have.
        isCoreLibraryDesugaringEnabled = true
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "com.kaushalya.iti"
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
        // The same key on every computer: Google login only works in builds
        // signed with a key that Firebase knows. Only for test APKs; it is
        // public, so nothing on Play may ever use it.
        getByName("debug") {
            storeFile = file("test.keystore")
            storePassword = "android"
            keyAlias = "androiddebugkey"
            keyPassword = "android"
        }
        if (keyProps.containsKey("storeFile")) {
            create("upload") {
                storeFile = file(keyProps.getProperty("storeFile"))
                storePassword = keyProps.getProperty("storePassword")
                keyAlias = keyProps.getProperty("keyAlias")
                keyPassword = keyProps.getProperty("keyPassword")
            }
        }
    }

    // Test APK only (-P small-apk=true): store the native code compressed, so
    // the file people share and download is smaller. The Play bundle is left
    // alone because Play compresses its downloads itself.
    if (project.hasProperty("small-apk")) {
        packaging {
            jniLibs {
                useLegacyPackaging = true
                // Plugins still bring x86_64 files. Without Flutter's own
                // x86_64 code they would make the app crash on such devices.
                excludes += "lib/x86_64/**"
            }
        }
    }

    buildTypes {
        release {
            signingConfig = if (keyProps.containsKey("storeFile"))
                signingConfigs.getByName("upload")
            else
                signingConfigs.getByName("debug")
            // Sends a file to Google on every build; only native crashes
            // would need it, so a build does not have to wait for it.
            configure<com.google.firebase.crashlytics.buildtools.gradle.CrashlyticsExtension> {
                mappingFileUploadEnabled = false
            }
        }
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.5")
}

flutter {
    source = "../.."
}
