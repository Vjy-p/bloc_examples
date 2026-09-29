import java.util.Base64

plugins {
    id("com.android.application")
    id("kotlin-android")

    // Flutter Gradle Plugin must be applied after
    // Android and Kotlin plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// ---------------------------------------------------------
// Dart Defines
// ---------------------------------------------------------

val dartEnvironmentVariables = mutableMapOf<String, String>()

if (project.hasProperty("dart-defines")) {
    val dartDefines = project
        .property("dart-defines")
        .toString()
        .split(",")

    dartDefines.forEach { encoded ->
        try {
            val decoded = String(
                Base64.getDecoder().decode(encoded),
                Charsets.UTF_8
            )

            val pair = decoded.split("=", limit = 2)

            if (pair.size == 2) {
                dartEnvironmentVariables[pair[0]] = pair[1]
            }
        } catch (e: Exception) {
            println("Failed to decode dart-define: $encoded")
        }
    }
}

// ---------------------------------------------------------
// Android
// ---------------------------------------------------------

android {
    namespace = "com.example.bloc_examples"

    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_17.toString()
    }

    defaultConfig {
        applicationId = "com.example.bloc_examples"

        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion

        versionCode = flutter.versionCode
        versionName = flutter.versionName

        // -------------------------------------------------
        // Google Maps API Key
        // -------------------------------------------------

        manifestPlaceholders["GOOGLE_MAPS_KEY"] =
            dartEnvironmentVariables["GOOGLE_MAPS_KEY"] ?: ""
    }

    buildTypes {
        release {
            // TODO: Replace with your release signing config.
            signingConfig = signingConfigs.getByName("debug")
        }
    }
}

// ---------------------------------------------------------
// Flutter
// ---------------------------------------------------------

flutter {
    source = "../.."
}