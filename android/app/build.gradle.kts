import java.io.File
import java.util.Properties

plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Release signing is read from android/key.properties, which is never committed.
val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
val hasReleaseKey = keystorePropertiesFile.exists()
if (hasReleaseKey) {
    keystorePropertiesFile.inputStream().use { keystoreProperties.load(it) }
}

android {
    namespace = "com.the_lazy_bear_club.nut_sort"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "com.the_lazy_bear_club.nut_sort"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName

        // AdMob app id. The default is Google's public test id; set the real
        // one with -PadmobAppId=... or in gradle.properties before release.
        manifestPlaceholders["admobAppId"] =
            project.findProperty("admobAppId") as String?
                ?: "ca-app-pub-3940256099942544~3347511713"
    }

    signingConfigs {
        create("release") {
            if (hasReleaseKey) {
                keyAlias = keystoreProperties.getProperty("keyAlias")
                keyPassword = keystoreProperties.getProperty("keyPassword")
                storeFile = resolveUploadKeystore(keystoreProperties.getProperty("storeFile"))
                storePassword = keystoreProperties.getProperty("storePassword")
            }
        }
    }

    lint {
        // webview_flutter_android currently crashes lintVital with AGP 9 / Kotlin 2.4.
        checkReleaseBuilds = false
        abortOnError = false
    }

    buildTypes {
        release {
            // Play rejects debug-signed bundles. Credentials come from
            // android/key.properties; a missing file fails the release task
            // graph below instead of falling back to the debug key.
            signingConfig = signingConfigs.getByName("release")
            isMinifyEnabled = true
            isShrinkResources = true
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro",
            )
        }
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

// Google's test app id earns nothing and must not reach players. The ad unit
// ids are in lib/core/constants/ad_config.dart.
gradle.taskGraph.whenReady {
    val wantsRelease = allTasks.any { it.project == project && it.name.contains("Release") }
    if (wantsRelease && !hasReleaseKey) {
        throw GradleException(
            "Release builds require android/key.properties with storePassword, keyPassword, keyAlias, and storeFile.",
        )
    }
    if (wantsRelease && project.findProperty("admobAppId") == null) {
        // Flutter runs Gradle quietly, which hides anything below this level.
        logger.error("WARNING: release build uses the AdMob TEST app id. Not set: admobAppId")
    }
}

flutter {
    source = "../.."
}

/// Finds the existing upload keystore without changing aliases or passwords.
/// Relative paths are tried from android/, then from the project root.
fun resolveUploadKeystore(configured: String?): File {
    val path = configured?.trim().orEmpty()
    require(path.isNotEmpty()) { "storeFile is missing from key.properties" }
    val candidates = listOf(
        rootProject.file(path),
        rootProject.file("../$path"),
        rootProject.projectDir.parentFile.resolve(File(path).name),
    )
    return candidates.firstOrNull { it.isFile }
        ?: rootProject.file(path)
}
