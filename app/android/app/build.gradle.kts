import java.io.FileInputStream
import java.util.Properties
import org.gradle.api.logging.LogLevel

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Release signing (13_DEPLOYMENT.md section 3, owner Q-104, Q-105). Gradle reads
// the passwords from android/key.properties; nobody else needs to see them.
// Only a release build looks at the file (a debug run never does).
//  - No key.properties: the release APK is signed with the debug key and
//    Gradle prints a warning (someone building from the public source).
//  - A key.properties that exists but lacks an entry, or whose keystore is
//    missing or cannot be opened, fails the build.
val releaseRequested = gradle.startParameter.taskNames.any {
    it.contains("release", ignoreCase = true)
}
val keyPropertiesFile = rootProject.file("key.properties")
val useReleaseKey = releaseRequested && keyPropertiesFile.exists()
if (releaseRequested && !keyPropertiesFile.exists()) {
    // QUIET, not WARN: the Flutter tool runs Gradle with --quiet, which hides
    // warnings (Q-106).
    logger.log(
        LogLevel.QUIET,
        "key.properties not found: this release APK is signed with the DEBUG key. " +
            "Fine for your own phone; it cannot update an official Everkept release."
    )
}
val keyProperties = Properties()
if (useReleaseKey) {
    FileInputStream(keyPropertiesFile).use { keyProperties.load(it) }
    for (name in listOf("storePassword", "keyPassword", "keyAlias", "storeFile")) {
        if (keyProperties.getProperty(name).isNullOrBlank()) {
            throw GradleException("key.properties has no value for $name")
        }
    }
    val storeFileName = keyProperties.getProperty("storeFile")
    if (!file(storeFileName).isFile) {
        throw GradleException("key.properties: the keystore file $storeFileName cannot be opened")
    }
}

android {
    namespace = "com.healthjournal.app"
    // flutter_local_notifications 23 needs compileSdk 37 (its README, P9-T1);
    // Flutter's own default is 36.
    compileSdk = 37
    ndkVersion = flutter.ndkVersion

    compileOptions {
        // flutter_local_notifications needs core library desugaring (P9-T1).
        isCoreLibraryDesugaringEnabled = true
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "com.everkept.app"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = 29
        multiDexEnabled = true
        targetSdk = flutter.targetSdkVersion
        // Uses the version code from pubspec.yaml. When using split APKs, 1000 * ABI_VERSION
        // is added automatically by Flutter. (https://developer.android.com/studio/build/configure-apk-splits#configure-APK-versions)
        // You can force using the value of versionCode by specifying the `-P force-version-code-ignoring-abi=true`
        // flag during build.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        // Patrol's Android setup (owner Q-97): IT-12 and IT-13 only.
        testInstrumentationRunner = "pl.leancode.patrol.PatrolJUnitRunner"
        testInstrumentationRunnerArguments["clearPackageData"] = "true"
    }

    testOptions {
        execution = "ANDROIDX_TEST_ORCHESTRATOR"
    }

    signingConfigs {
        if (useReleaseKey) {
            create("release") {
                keyAlias = keyProperties.getProperty("keyAlias")
                keyPassword = keyProperties.getProperty("keyPassword")
                storeFile = file(keyProperties.getProperty("storeFile"))
                storePassword = keyProperties.getProperty("storePassword")
            }
        }
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName(if (useReleaseKey) "release" else "debug")
        }
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
        // DEP-06: deprecated Android/Kotlin APIs in our own code fail the build.
        allWarningsAsErrors = true
    }
}

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
    androidTestUtil("androidx.test:orchestrator:1.5.1")
}

flutter {
    source = "../.."
}
