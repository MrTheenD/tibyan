import java.util.Base64
import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
    id("io.sentry.android.gradle")
}

// The upload key for Google Play, kept outside the repository
// (android/key.properties, ignored by git). Without it, release builds
// fall back to the debug key so `flutter run --release` still works.
val keyProperties = Properties().apply {
    val file = rootProject.file("key.properties")
    if (file.exists()) file.inputStream().use { load(it) }
}

// The store this build is for, from `--dart-define=TIBYAN_STORE=huawei`
// (Flutter hands the dart-defines to Gradle base64-encoded). The Huawei
// AppGallery build has no Google Play services: the Wear OS bridge is left
// out (src/huawei instead of src/gms) and so is play-services-wearable
// (docs/HUAWEI.md). Any other value, or none, is the Play/GitHub build.
val tibyanStore: String = (project.findProperty("dart-defines") as String?)
    ?.split(",")
    ?.mapNotNull { runCatching { String(Base64.getDecoder().decode(it)) }.getOrNull() }
    ?.firstOrNull { it.startsWith("TIBYAN_STORE=") }
    ?.substringAfter("=")
    ?: "play"
val huaweiBuild = tibyanStore == "huawei"

// The full-screen adhan over the lock screen (USE_FULL_SCREEN_INTENT), in
// every Android build: Play (declared in Play Console: Full-screen intent,
// alarm use) and Huawei alike (docs/RELEASE.md).
val fullScreenAdhan: Boolean = true

android {
    namespace = "app.tibyan.tibyan"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
        // flutter_local_notifications schedules with java.time on older
        // Android versions.
        isCoreLibraryDesugaringEnabled = true
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "app.tibyan.tibyan"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = maxOf(flutter.minSdkVersion, 24)
        targetSdk = flutter.targetSdkVersion
        // Uses the version code from pubspec.yaml. When using split APKs, 1000 * ABI_VERSION
        // is added automatically by Flutter. (https://developer.android.com/studio/build/configure-apk-splits#configure-APK-versions)
        // You can force using the value of versionCode by specifying the `-P force-version-code-ignoring-abi=true`
        // flag during build.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        // The name under the icon. Huawei approved the listing with the
        // localized name alone (تبيان / Tibyan, PR #77), so its build keeps
        // that; other builds carry both names so launcher search finds the
        // app by either.
        manifestPlaceholders["appLabel"] =
            if (huaweiBuild) "@string/app_name" else "@string/app_name_both"
    }

    signingConfigs {
        if (keyProperties.containsKey("storeFile")) {
            create("upload") {
                storeFile = file(keyProperties["storeFile"] as String)
                storePassword = keyProperties["storePassword"] as String
                keyAlias = keyProperties["keyAlias"] as String
                keyPassword = keyProperties["keyPassword"] as String
            }
        }
    }

    // FULLSCREEN_ADHAN=true: src/fullscreen's manifest (the permission) is
    // merged into every build type of every build.
    if (fullScreenAdhan) {
        for (type in listOf("debug", "profile", "release")) {
            sourceSets.maybeCreate(type).manifest.srcFile("src/fullscreen/AndroidManifest.xml")
        }
    }
    sourceSets["main"].java.srcDir(if (huaweiBuild) "src/huawei/kotlin" else "src/gms/kotlin")

    packaging {
        jniLibs {
            pickFirsts += "**/libonnxruntime.so"
        }
    }

    buildTypes {
        debug {
            // A separate id/label so a debug build sits beside the store app.
            applicationIdSuffix = ".debug"
            manifestPlaceholders["appLabel"] = "تبيان تجريبي"
        }
        release {
            signingConfig = signingConfigs.findByName("upload")
                ?: signingConfigs.getByName("debug")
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

// R8 mapping for GlitchTip (errors.altibyan.app). The plugin writes a UUID into
// assets/sentry-debug-meta.properties of every minified build, so the Sentry SDK can
// tell GlitchTip which mapping deobfuscates a crash. It uploads that mapping only
// when SENTRY_AUTH_TOKEN is set (source ~/.config/tibyan/glitchtip.env); without it
// builds stay offline and still succeed. Everything else the plugin can do is off:
// Dart/native symbols and dSYMs go through tools/upload_symbols.sh.
val sentryToken: String? = System.getenv("SENTRY_AUTH_TOKEN")?.takeIf { it.isNotBlank() }
sentry {
    includeProguardMapping.set(true)
    autoUploadProguardMapping.set(sentryToken != null)
    sentryToken?.let { authToken.set(it) }
    System.getenv("SENTRY_URL")?.let { url.set(it) }
    System.getenv("SENTRY_ORG")?.let { org.set(it) }
    System.getenv("SENTRY_PROJECT")?.let { projectName.set(it) }
    uploadNativeSymbols.set(false)
    includeNativeSources.set(false)
    includeSourceContext.set(false)
    includeDependenciesReport.set(false)
    telemetry.set(false)
    tracingInstrumentation { enabled.set(false) }
    autoInstallation { enabled.set(false) }
}

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
    testImplementation("junit:junit:4.13.2")
    // The real org.json for unit tests (the android.jar one is a stub).
    testImplementation("org.json:json:20240303")
    // «الساعة»: the Wear OS app (android/wear) through the Data Layer.
    if (!huaweiBuild) {
        implementation("com.google.android.gms:play-services-wearable:19.0.0")
    } else {
        // «الساعة» on Huawei watches through Wear Engine (docs/HUAWEI-WATCH.md).
        implementation("com.huawei.hms:wearengine:5.0.3.300")
    }
}

// Huawei's Maven repository, only for the Huawei build's Wear Engine.
if (huaweiBuild) {
    repositories {
        maven { url = uri("https://developer.huawei.com/repo/") }
    }
}
