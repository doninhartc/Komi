import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "dev.komi.komi"
    compileSdk = 37
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
        // Exigido pelo ota_update (atualização dentro do app).
        isCoreLibraryDesugaringEnabled = true
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "dev.komi.komi"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = 24
        targetSdk = flutter.targetSdkVersion
        // Uses the version code from pubspec.yaml. When using split APKs, 1000 * ABI_VERSION
        // is added automatically by Flutter. (https://developer.android.com/studio/build/configure-apk-splits#configure-APK-versions)
        // You can force using the value of versionCode by specifying the `-P force-version-code-ignoring-abi=true`
        // flag during build.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    // Flavors: "app" é o Komi do usuário; "itest" é um app separado
    // (dev.komi.komi.itest) para os testes de integração, que o Flutter
    // desinstala e reinstala — assim os dados do usuário nunca são apagados.
    flavorDimensions += "target"
    productFlavors {
        create("app") {
            dimension = "target"
            manifestPlaceholders["appLabel"] = "Komi"
        }
        create("itest") {
            dimension = "target"
            applicationIdSuffix = ".itest"
            manifestPlaceholders["appLabel"] = "Komi (testes)"
        }
    }

    // Chave de release própria: só vale se existir android/key.properties
    // (ver key.properties.example). Sem ele, o release usa a chave de debug,
    // que é a cadastrada hoje no login Google. Trocar a chave exige cadastrar
    // o novo SHA-1 no Google Cloud, senão o login deixa de funcionar.
    val keyProps = Properties().apply {
        val f = rootProject.file("key.properties")
        if (f.exists()) f.inputStream().use { load(it) }
    }
    if (keyProps.isNotEmpty()) {
        signingConfigs {
            create("release") {
                storeFile = file(keyProps.getProperty("storeFile"))
                storePassword = keyProps.getProperty("storePassword")
                keyAlias = keyProps.getProperty("keyAlias")
                keyPassword = keyProps.getProperty("keyPassword")
            }
        }
    }

    buildTypes {
        release {
            signingConfig = if (keyProps.isNotEmpty()) {
                signingConfigs.getByName("release")
            } else {
                signingConfigs.getByName("debug")
            }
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
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.5")
    // libarchive: leitura de CBR (RAR4, RAR5, sólido) e outros formatos.
    // Bibliotecas nativas alinhadas a 16 KB (exigência do Android 15+/Play).
    implementation("me.zhanghai.android.libarchive:library:1.1.7")
}
