import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Release-Signatur nur mit eigenem Schlüssel: app/android/key.properties
// (nie einchecken, siehe docs/APP.md). Ohne die Datei bleibt die
// Release-APK unsigniert – es wird nie mit dem Debug-Schlüssel signiert.
val schluesselDatei = rootProject.file("key.properties")
val schluessel = Properties().apply {
    if (schluesselDatei.exists()) schluesselDatei.inputStream().use { load(it) }
}

android {
    namespace = "de.belegscanner.app"
    // receive_sharing_intent 1.9 verlangt compileSdk 37 (targetSdk bleibt beim Flutter-Standard).
    compileSdk = 37
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "de.belegscanner.app"
        // Android 10: MediaStore mit RELATIVE_PATH ohne Speicherberechtigung.
        minSdk = 29
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        if (schluesselDatei.exists()) {
            create("release") {
                storeFile = file(schluessel.getProperty("storeFile"))
                storePassword = schluessel.getProperty("storePassword")
                keyAlias = schluessel.getProperty("keyAlias")
                keyPassword = schluessel.getProperty("keyPassword")
            }
        }
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.findByName("release")
            isMinifyEnabled = true
            isShrinkResources = true
            proguardFiles(getDefaultProguardFile("proguard-android-optimize.txt"), "proguard-rules.pro")
        }
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

flutter {
    source = "../.."
}
