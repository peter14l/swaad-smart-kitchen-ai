import java.util.Properties
import java.io.FileInputStream

plugins {
    id("com.android.application")
    id("kotlin-android")
    id("dev.flutter.flutter-gradle-plugin")
}

fun loadLocalProperties(): Properties {
    val localProps = Properties()
    val localFile = rootProject.file("key.local.properties")
    if (localFile.exists()) {
        localProps.load(FileInputStream(localFile))
    }
    return localProps
}

fun loadKeyProperties(): Properties {
    val envStorePassword = System.getenv("SIGNING_STORE_PASSWORD")
    if (envStorePassword != null) {
        val envProps = Properties()
        envProps.setProperty("storePassword", envStorePassword)
        envProps.setProperty("keyPassword", System.getenv("SIGNING_KEY_PASSWORD"))
        envProps.setProperty("keyAlias", System.getenv("SIGNING_KEY_ALIAS"))
        envProps.setProperty("storeFile", System.getenv("SIGNING_STORE_FILE"))
        return envProps
    }

    val propFile = rootProject.file("key.properties")
    if (propFile.exists()) {
        val props = Properties()
        props.load(FileInputStream(propFile))
        return props
    }

    return loadLocalProperties()
}

val keyProps = loadKeyProperties()

android {
    namespace = "com.example.swaad_smart_kitchen_ai"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        isCoreLibraryDesugaringEnabled = true
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_17.toString()
    }

    defaultConfig {
        applicationId = "com.example.swaad_smart_kitchen_ai"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        create("release") {
            val storeFilePath = keyProps.getProperty("storeFile")
            if (storeFilePath != null) {
                storeFile = file(storeFilePath)
                storePassword = keyProps.getProperty("storePassword")
                keyAlias = keyProps.getProperty("keyAlias")
                keyPassword = keyProps.getProperty("keyPassword")
            }
        }
    }

    buildTypes {
        release {
            val storeFilePath = keyProps.getProperty("storeFile")
            signingConfig = if (storeFilePath != null) {
                signingConfigs.getByName("release")
            } else {
                signingConfigs.getByName("debug")
            }

            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro"
            )
        }
    }

    splits {
        abi {
            isUniversalApk = false
            isEnable = true
            reset()
            include("arm64-v8a", "armeabi-v7a", "x86_64")
        }
    }

    applicationVariants.all {
        val variant = this
        variant.outputs
            .map { it as com.android.build.gradle.internal.api.BaseVariantOutputImpl }
            .forEach { output ->
                val abi = output.getFilter(com.android.build.OutputFile.ABI)
                output.outputFileName = "swaad-v${variant.versionName}-${abi}.apk"
            }
    }
}

flutter {
    source = "../.."
}

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
}
