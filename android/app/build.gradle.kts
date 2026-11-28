import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

val localProps = Properties().apply {
    val localPropsFile = rootProject.file("local.properties")
    if (localPropsFile.exists()) {
        localPropsFile.inputStream().use { stream -> load(stream) }
    }
}

fun resolveConfigValue(key: String): String {
    return (
        project.findProperty(key)?.toString()
            ?: localProps.getProperty(key)
            ?: System.getenv(key)
            ?: ""
        ).trim()
}

val keyProperties = Properties().apply {
    val keyPropsFile = rootProject.file("key.properties")
    if (keyPropsFile.exists()) {
        keyPropsFile.inputStream().use { stream -> load(stream) }
    }
}

val hasReleaseKeystore = listOf("storeFile", "storePassword", "keyAlias", "keyPassword")
    .all { key -> !keyProperties.getProperty(key).isNullOrBlank() }

val facebookAppId = resolveConfigValue("FACEBOOK_APP_ID")
val facebookClientToken = resolveConfigValue("FACEBOOK_CLIENT_TOKEN")
val facebookAutoInitEnabled = (
    facebookAppId.isNotEmpty() &&
        facebookClientToken.isNotEmpty() &&
        facebookAppId != "000000000000000"
    ).toString()
val fbLoginProtocolScheme =
    if (facebookAppId.isNotEmpty()) "fb$facebookAppId" else "fb000000000000000"
val googleMapsApiKey = resolveConfigValue("GOOGLE_MAPS_API_KEY")

android {
    namespace = "com.layatanahi.store"
    compileSdk = maxOf(flutter.compileSdkVersion, 35)
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
        isCoreLibraryDesugaringEnabled = true
    }

    buildFeatures {
        resValues = true
    }

    defaultConfig {
        applicationId = "com.layatanahi.store"
        minSdk = maxOf(flutter.minSdkVersion, 23)
        targetSdk = maxOf(flutter.targetSdkVersion, 35)
        versionCode = flutter.versionCode
        versionName = flutter.versionName

        resValue("string", "facebook_app_id", facebookAppId)
        resValue("string", "facebook_client_token", facebookClientToken)
        resValue("string", "fb_login_protocol_scheme", fbLoginProtocolScheme)
        manifestPlaceholders["googleMapsApiKey"] = googleMapsApiKey
        manifestPlaceholders["facebookAutoInitEnabled"] = facebookAutoInitEnabled
    }

    signingConfigs {
        if (hasReleaseKeystore) {
            create("release") {
                keyAlias = keyProperties.getProperty("keyAlias").trim()
                keyPassword = keyProperties.getProperty("keyPassword").trim()
                storeFile = rootProject.file(keyProperties.getProperty("storeFile").trim())
                storePassword = keyProperties.getProperty("storePassword").trim()
            }
        }
    }

    buildTypes {
        release {
            if (hasReleaseKeystore) {
                signingConfig = signingConfigs.getByName("release")
            } else {
                logger.warn(
                    "WARNING: android/key.properties not found; signing release build with debug key. " +
                        "Configure android/key.properties before uploading to Google Play.",
                )
                signingConfig = signingConfigs.getByName("debug")
            }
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

flutter {
    source = "../.."
}

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
    implementation("androidx.biometric:biometric:1.1.0")
    implementation("androidx.credentials:credentials:1.5.0")
    implementation("androidx.credentials:credentials-play-services-auth:1.5.0")
}

if (file("google-services.json").exists()) {
    apply(plugin = "com.google.gms.google-services")
}
