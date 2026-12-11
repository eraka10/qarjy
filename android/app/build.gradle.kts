plugins {
    id("com.android.application")
    // Flutter Gradle Plugin Android және Kotlin плагиндерінен кейін қосылуы тиіс.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "kz.sabyr.qarjy"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // Firebase Console-да тіркелген Android пакет атауы
        applicationId = "kz.sabyr.qarjy"
        // Firebase кітапханалары кемінде Android 6.0 (API 23) талап етеді
        minSdk = maxOf(flutter.minSdkVersion, 23)
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    buildTypes {
        release {
            // Оқу жобасы: release APK debug кілтімен қол қойылады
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
