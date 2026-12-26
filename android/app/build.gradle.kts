import java.util.Base64

// Google Maps API key (hardcode nahi): pehle --dart-define=GOOGLE_MAPS_API_KEY=...
// se (Flutter use base64 karke "dart-defines" gradle property mein bhejta hai),
// warna environment variable / -PGOOGLE_MAPS_API_KEY gradle property se.
// Key na mile to khali string: app drawn-map fallback dikhati hai.
fun googleMapsApiKey(): String {
    val dartDefines = project.findProperty("dart-defines")?.toString().orEmpty()
    for (encoded in dartDefines.split(",")) {
        if (encoded.isBlank()) continue
        val decoded = try {
            String(Base64.getDecoder().decode(encoded), Charsets.UTF_8)
        } catch (e: IllegalArgumentException) {
            continue
        }
        if (decoded.startsWith("GOOGLE_MAPS_API_KEY=")) {
            return decoded.substringAfter("=").trim()
        }
    }
    val fromProperty = project.findProperty("GOOGLE_MAPS_API_KEY")?.toString().orEmpty()
    if (fromProperty.isNotBlank()) return fromProperty.trim()
    return System.getenv("GOOGLE_MAPS_API_KEY")?.trim().orEmpty()
}

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.example.splyzo_customer"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "com.example.splyzo_customer"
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
        // AndroidManifest ke ${GOOGLE_MAPS_API_KEY} placeholder ki value.
        manifestPlaceholders["GOOGLE_MAPS_API_KEY"] = googleMapsApiKey()
    }

    buildTypes {
        release {
            // TODO: Add your own signing config for the release build.
            // Signing with the debug keys for now, so `flutter run --release` works.
            signingConfig = signingConfigs.getByName("debug")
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
