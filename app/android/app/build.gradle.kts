import java.io.FileInputStream
import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Chave de sinatura para Google Play: android/key.properties (non vai ao repositorio).
// Debe ser a mesma chave da app de 2016 (SHA1 B8:92:79:85:...).
val propsChave = Properties()
val ficheiroChave = rootProject.file("key.properties")
if (ficheiroChave.exists()) {
    propsChave.load(FileInputStream(ficheiroChave))
}

android {
    namespace = "com.cuacfm.isto_e_galego"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "com.cuacfm.istoegalego.org"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        if (ficheiroChave.exists()) {
            create("release") {
                keyAlias = propsChave.getProperty("keyAlias")
                keyPassword = propsChave.getProperty("keyPassword")
                storeFile = propsChave.getProperty("storeFile")?.let { file(it) }
                storePassword = propsChave.getProperty("storePassword")
            }
        }
    }

    buildTypes {
        release {
            // Con android/key.properties asina coa chave de Google Play; sen el, coa de depuración
            // (vale para `flutter run --release`, pero Google Play rexeitará ese APK/AAB).
            signingConfig = if (ficheiroChave.exists()) signingConfigs.getByName("release")
                            else signingConfigs.getByName("debug")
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
