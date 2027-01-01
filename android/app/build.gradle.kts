plugins { id("com.android.application") }

// Star Trek: Deep Space Nine: The Fallen on OldUnreal 469e for Android: the glibc engine inside the app, the game's data from the
// player's own install (docs/ANDROID.md).
// Release signing: a keystore outside the repository (default ~/.config/ds9-fallen-android/release.jks, its password in release.pass
// next to it; or DS9_RELEASE_KEYSTORE / DS9_RELEASE_PASSFILE). Without it, assembleRelease builds an unsigned APK.
val releaseKeystore = file(System.getenv("DS9_RELEASE_KEYSTORE") ?: "${System.getProperty("user.home")}/.config/ds9-fallen-android/release.jks")
val releasePassFile = file(System.getenv("DS9_RELEASE_PASSFILE") ?: "${releaseKeystore.parent}/release.pass")

android {
    namespace = "org.realgamers.ds9fallen"
    compileSdk = 35
    buildToolsVersion = "35.0.0"
    ndkVersion = "27.2.12479018"
    defaultConfig {
        applicationId = "org.realgamers.ds9fallen"
        minSdk = 29
        targetSdk = 34
        versionCode = (project.findProperty("ds9VersionCode") as String? ?: "1").toInt()
        versionName = project.findProperty("ds9VersionName") as String? ?: "0.0.0-dev"
    }
    signingConfigs {
        if (releaseKeystore.isFile && releasePassFile.isFile) create("release") {
            storeFile = releaseKeystore; storePassword = releasePassFile.readText().trim()
            keyAlias = "ds9fallen"; keyPassword = releasePassFile.readText().trim()
        }
    }
    // the glibc loader, libraries and engine modules ship as lib*.so files, extracted to the (executable) native library folder, never stripped
    packaging { jniLibs { useLegacyPackaging = true; keepDebugSymbols += setOf("**/*.so") } }
    buildTypes {
        debug { isMinifyEnabled = false; applicationIdSuffix = project.findProperty("ds9DebugSuffix") as String? ?: "" }   // -Pds9DebugSuffix=.test: a debug build that installs beside the player's app, with its own settings
        release { isMinifyEnabled = false; signingConfig = signingConfigs.findByName("release") }
    }
    // src/ds9-res: the launcher icon, made from the player's DS9.exe by tools/android_icon.py (game artwork: never committed)
    sourceSets["main"].res.srcDirs("src/main/res", "src/ds9-res")
}
