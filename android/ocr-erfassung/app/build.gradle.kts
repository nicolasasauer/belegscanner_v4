plugins {
    id("com.android.application")
    id("org.jetbrains.kotlin.android")
}

android {
    namespace = "de.belegscanner.ocrerfassung"
    compileSdk = 35

    defaultConfig {
        applicationId = "de.belegscanner.ocrerfassung"
        minSdk = 26
        targetSdk = 35
        versionCode = 1
        versionName = "0.1.0"
        testInstrumentationRunner = "androidx.test.runner.AndroidJUnitRunner"
    }

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }
    kotlinOptions {
        jvmTarget = "17"
    }
}

dependencies {
    // Gebündeltes Modell (lateinische Schrift), läuft ohne Play-Dienste und
    // ohne Download im Emulator. Version auch in OcrAufzeichnung.MLKIT_VERSION.
    implementation("com.google.mlkit:text-recognition:16.0.1")

    androidTestImplementation("androidx.test:runner:1.6.2")
    androidTestImplementation("androidx.test.ext:junit:1.2.1")
    androidTestImplementation("com.google.android.gms:play-services-tasks:18.2.0")
}
