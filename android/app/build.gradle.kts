import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(keystorePropertiesFile.inputStream())
}

val appIdSuffix = System.getenv("APP_ID_SUFFIX") ?: ""

android {
    namespace = "com.electricitybillpakistan"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    signingConfigs {
        if (keystorePropertiesFile.exists()) {
            val requiredKeys = listOf("keyAlias", "keyPassword", "storeFile", "storePassword")
            val missingKeys = requiredKeys.filter { keystoreProperties.getProperty(it) == null }
            require(missingKeys.isEmpty()) {
                "android/key.properties is missing required keys: ${missingKeys.joinToString(", ")}"
            }
            create("release") {
                keyAlias = keystoreProperties["keyAlias"] as String
                keyPassword = keystoreProperties["keyPassword"] as String
                storeFile = file(keystoreProperties["storeFile"] as String)
                storePassword = keystoreProperties["storePassword"] as String
            }
        }
    }

    defaultConfig {
        applicationId = "com.electricitybillpakistan$appIdSuffix"
        manifestPlaceholders["appLabel"] =
            if (appIdSuffix.isEmpty()) "Electricity Bill Pakistan" else "Electricity Bill Pakistan (Mod)"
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

    buildTypes {
        release {
            // Wire up the release signing config when key.properties is
            // present. The fallback to debug keys below only lets *non-release*
            // builds configure cleanly on machines without a keystore; the
            // task-graph guard further down aborts any actual release build
            // (assemble/bundle/install Release) so a production artifact can
            // never be silently debug-signed.
            signingConfig = if (keystorePropertiesFile.exists()) {
                signingConfigs.getByName("release")
            } else {
                signingConfigs.getByName("debug")
            }
        }
    }
}

// Fail release builds loudly when no signing keystore is configured,
// instead of shipping a debug-signed APK/AAB that cannot be updated
// through the Play Store.
gradle.taskGraph.whenReady {
    val isReleaseBuild = allTasks.any { it.name.contains("Release") }
    if (isReleaseBuild && !keystorePropertiesFile.exists()) {
        throw GradleException(
            "Release signing is not configured: create android/key.properties " +
                "(see README 'Release builds') before building a release artifact. " +
                "Refusing to build a debug-signed release.",
        )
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
