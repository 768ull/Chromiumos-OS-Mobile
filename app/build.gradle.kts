plugins {
    id("com.android.application")
    id("org.jetbrains.kotlin.android")
}

android {
    namespace = "org.chromiumos.mobile"
    compileSdk = 35

    defaultConfig {
        applicationId = "org.chromiumos.mobile.ash"
        minSdk = 29
        // Kept below Android 10 to preserve the executable-userland model
        // used by Termux-style rootless Linux. Validate Android 14 behavior on-device.
        targetSdk = 28
        versionCode = providers.gradleProperty("VERSION_CODE").orElse("2").get().toInt()
        versionName = providers.gradleProperty("VERSION_NAME").orElse("0.2.0").get()
    }

    flavorDimensions += "installation"
    productFlavors {
        create("standard") {
            dimension = "installation"
        }
        create("separate") {
            dimension = "installation"
            applicationIdSuffix = ".separate"
            resValue("string", "app_name", "ChromiumOS Mobile (separado)")
        }
    }

    buildFeatures {
        aidl = true
    }

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    kotlinOptions {
        jvmTarget = "17"
    }

    buildTypes {
        debug {
            applicationIdSuffix = ".debug"
            versionNameSuffix = "-debug"
        }
        release {
            // APKs will be signed by the release pipeline after integration tests.
            isMinifyEnabled = false
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro"
            )
        }
    }

    packaging {
        jniLibs.useLegacyPackaging = true
    }
}

dependencies {
    implementation("androidx.core:core:1.15.0")
    implementation("androidx.annotation:annotation:1.9.1")
}
