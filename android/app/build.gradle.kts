import java.util.Properties

plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// The app's `.env`, the same file Dart reads.
val appEnv = Properties().apply {
    val file = rootProject.file("../.env")
    if (file.exists()) file.inputStream().use { load(it) }
}

// The Play signing key: from the environment (CI) or android/key.properties.
val signing = Properties().apply {
    val file = rootProject.file("key.properties")
    if (file.exists()) file.inputStream().use { load(it) }
}
fun signingValue(env: String, key: String): String? =
    (System.getenv(env) ?: signing.getProperty(key))?.takeIf { it.isNotBlank() }
val keystorePath = signingValue("ANDROID_KEYSTORE_PATH", "storeFile")

android {
    namespace = "com.rasa.rasa"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // The app's permanent name on Google Play. The namespace above is only
        // for the code and keeps the old name.
        applicationId = "com.relaxxify.app"
        minSdk = 24 // flutter_contacts 2.x needs API 24+ (secure storage needs 23+)
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName

        // Google Analytics and push read these before Dart starts. Without
        // them in `.env`, both stay off.
        mapOf(
            "google_app_id" to "FIREBASE_APP_ID",
            "google_api_key" to "FIREBASE_API_KEY",
            "project_id" to "FIREBASE_PROJECT_ID",
            "gcm_defaultSenderId" to "FIREBASE_SENDER_ID",
        ).forEach { (name, key) ->
            val value = appEnv.getProperty(key)?.trim()
            if (!value.isNullOrEmpty()) resValue("string", name, value)
        }
    }

    signingConfigs {
        if (keystorePath != null) {
            create("release") {
                storeFile = file(keystorePath)
                storePassword = signingValue("ANDROID_KEYSTORE_PASSWORD", "storePassword")
                keyAlias = signingValue("ANDROID_KEY_ALIAS", "keyAlias")
                keyPassword = signingValue("ANDROID_KEY_PASSWORD", "keyPassword")
            }
        }
    }

    buildTypes {
        release {
            // Without the real key (another developer's laptop) the debug key
            // still gives an installable app, but never one for Play.
            signingConfig = signingConfigs.getByName(
                if (keystorePath != null) "release" else "debug",
            )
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
