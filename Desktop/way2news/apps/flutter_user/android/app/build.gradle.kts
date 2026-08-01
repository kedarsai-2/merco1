plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

import java.util.Properties
import java.io.FileInputStream

val keystorePropertiesFile = rootProject.file("key.properties")
val keystoreProperties = Properties()
if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(FileInputStream(keystorePropertiesFile))
}
val isReleaseBuild = gradle.startParameter.taskNames.any {
    it.contains("release", ignoreCase = true)
}
if (isReleaseBuild && !keystorePropertiesFile.exists()) {
    throw GradleException(
        "Release signing is not configured. Provide android/key.properties via the CI secret store."
    )
}
if (file("google-services.json").exists()) {
    apply(plugin = "com.google.gms.google-services")
}

android {
    namespace = "com.way2news.flutter_user"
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
        applicationId = "com.way2news.flutter_user"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        create("release") {
            if (keystorePropertiesFile.exists()) {
                keyAlias = keystoreProperties["keyAlias"] as String
                keyPassword = keystoreProperties["keyPassword"] as String
                storeFile = file(keystoreProperties["storeFile"] as String)
                storePassword = keystoreProperties["storePassword"] as String
            }
        }
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName("release")
        }
    }
}

flutter {
    source = "../.."
}

// integration_test is a dev-only SDK plugin that has Android native code.
// Flutter's Gradle plugin registers it in GeneratedPluginRegistrant.java for all build types,
// but the native class is not compiled into release APKs, causing a javac error.
// This hook strips the integration_test entry from the generated registrant before release compilation.
afterEvaluate {
    tasks.matching { it.name == "compileReleaseJavaWithJavac" }.configureEach {
        doFirst {
            val registrant = project.file(
                "src/main/java/io/flutter/plugins/GeneratedPluginRegistrant.java"
            )
            if (registrant.exists()) {
                val cleaned = registrant.readText()
                    .lines()
                    .filterNot { it.contains("integration_test") }
                    .joinToString("\n")
                registrant.writeText(cleaned)
            }
        }
    }
}
