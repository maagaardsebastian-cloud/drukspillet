// android/app/build.gradle.kts
import java.util.Properties
import java.io.FileInputStream

plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// === Load keystore props (prøv flere kendte placeringer) ===
val keyFiles = listOf(
    rootProject.file("android/key.properties"),
    rootProject.file("key.properties"),
    rootProject.file("android/app/key.properties"),
)
val keystorePropertiesFile = keyFiles.firstOrNull { it.exists() }
val keystoreProperties = Properties().apply {
    if (keystorePropertiesFile != null) {
        load(FileInputStream(keystorePropertiesFile))
        println("Using keystore props from: ${keystorePropertiesFile.path}")
    } else {
        println("WARNING: key.properties not found. Release signing will fail.")
    }
}

android {
    namespace = "dk.maagaard.drukspillet"   // <- dit package id
    compileSdk = flutter.compileSdkVersion
    ndkVersion = "27.0.12077973"

    defaultConfig {
        applicationId = "dk.maagaard.drukspillet" // <- samme i Play Console
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11
    }
    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_11.toString()
    }

    // === Release signing config ===
    signingConfigs {
        create("release") {
            if (keystorePropertiesFile != null) {
                val sf = keystoreProperties["storeFile"] as String
                storeFile = file(sf)
                storePassword = keystoreProperties["storePassword"] as String
                keyAlias = keystoreProperties["keyAlias"] as String
                keyPassword = keystoreProperties["keyPassword"] as String
            }
        }
    }

    buildTypes {
        release {
            // Brug release-signering (IKKE debug)
            signingConfig = signingConfigs.getByName("release")

            // Fix for “Removing unused resources requires code shrinking…”
            // (vælg ELLER minify+shrink = true, ELLER slå begge fra)
            isMinifyEnabled = true
            isShrinkResources = true

            // Standard ProGuard/Rules
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro"
            )
        }
        debug {
            // uændret
        }
    }
}

flutter {
    source = "../.."
}
