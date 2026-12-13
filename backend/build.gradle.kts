plugins {
    base
}

allprojects {
    group = "com.aayushrautx.enterprise360"
    version = "0.0.1"

    repositories {
        mavenCentral()
    }
}

subprojects {
    tasks.register("prepareKotlinBuildScriptModel")

    pluginManager.withPlugin("java") {
        configure<JavaPluginExtension> {
            toolchain {
                languageVersion.set(JavaLanguageVersion.of(21))
            }
        }

        tasks.withType<JavaCompile> {
            options.compilerArgs.add("-parameters")
        }

    }
}
