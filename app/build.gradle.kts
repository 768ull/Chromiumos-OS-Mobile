plugins {
    id("com.android.application")
}

android {
    namespace = "org.chromiumos.mobile"
    compileSdk = 35

    defaultConfig {
        applicationId = "org.chromiumos.mobile"
        minSdk = 29
        targetSdk = 34
        versionCode = providers.gradleProperty("VERSION_CODE").orElse("1").get().toInt()
        versionName = providers.gradleProperty("VERSION_NAME").orElse("0.1.0").get()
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

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    buildTypes {
        debug {
            applicationIdSuffix = ".debug"
            versionNameSuffix = "-debug"
        }
        release {
            // APKs are signed by apksigner in CI so V1, V2, V3 and V4
            // are applied explicitly with the permanent release keystore.
            isMinifyEnabled = false
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro"
            )
        }
    }
}
