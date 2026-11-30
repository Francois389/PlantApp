import org.gradle.internal.os.OperatingSystem.current

plugins {
    java
    application
    alias(libs.plugins.kotlin.jvm)
    alias(libs.plugins.kotlin.spring)
    alias(libs.plugins.javafx)
    alias(libs.plugins.spring.boot)
    alias(libs.plugins.badass.runtime)
}

fun resolveVersion(): String =
    System.getenv("PLANTAPP_VERSION")
        ?: file("VERSION").readText().trim().takeIf { it.isNotBlank() }
        ?: runCatching {
            Runtime.getRuntime()
                .exec(arrayOf("git", "tag", "--sort=-version:refname"))
                .inputStream.bufferedReader().readLine()?.removePrefix("v")
        }.getOrNull()
        ?: throw RuntimeException("No version found")
version = resolveVersion()
group = "com.fsp"

configurations.all {
    resolutionStrategy {
        failOnNonReproducibleResolution()
        force("com.google.guava:guava:33.8.0-jre")
    }
}

tasks.withType<JavaCompile> {
    options.encoding = "UTF-8"
}

application {
    mainClass.set("com.fsp.plantapp.Launcher")
    applicationDefaultJvmArgs = listOf(
        "--enable-native-access=ALL-UNNAMED"
    )
}

kotlin {
    jvmToolchain(25)
}

javafx {
    version = "26"
    modules = listOf("javafx.controls")
}

dependencies {
    implementation(libs.javaspringfx)
    implementation(libs.plantuml)
    implementation(libs.fxsvgimage)
    implementation("com.github.hervegirod:fxsvgimage:1.7.3:cssparser")

    testImplementation(libs.junit.jupiter.api)
    testImplementation(libs.junit.platform.launcher)
    testRuntimeOnly(libs.junit.jupiter.engine)
}

tasks.withType<Test> {
    useJUnitPlatform()
}

tasks.named("jpackageImage") {
    dependsOn("runtime")
}

runtime {
    imageZip.set(project.file("${project.layout.buildDirectory.get()}/image.zip"))

    options.set(listOf("--strip-debug", "--compress", "2", "--no-header-files", "--no-man-pages"))

    // Modules nécessaires pour Spring Boot + JavaFX
    modules.set(listOf("java.desktop"))

    jpackage {
        imageName = "PlantApp"
        skipInstaller = false
        installerName = "PlantApp"
        appVersion = project.version.toString()

        val currentOs = current()
        val isWindows = currentOs.isWindows
        val isMac = currentOs.isMacOsX
        val isLinux = currentOs.isLinux

        val iconExt = when {
            isWindows -> "src/main/resources/PlantApp_Logo.ico"
            isMac -> "src/main/resources/PlantApp_Logo.icns"
            else -> "src/main/resources/PlantApp_Logo.png"
        }
        val iconPath = project.file(iconExt).absolutePath
        imageOptions = listOf("--icon", iconPath)

        targetPlatformName = "current" // build pour l'OS courant


        installerOptions = listOf(
            "--description", "PlantUML diagram editor",
            "--vendor", "fsp",
            "--verbose",
        ) + when {
            isMac -> listOf(
                "--mac-package-name", "PlantApp",
            )

            isLinux -> listOf(
                "--linux-shortcut",
                "--linux-package-name", "plantapp",
                "--linux-app-category", "Development",
                "--resource-dir", "packaging/linux",
            )

            isWindows -> listOf(
                "--win-shortcut",
                "--win-menu",
                "--win-dir-chooser",
                "--win-shortcut-prompt",
            )

            else -> emptyList()
        }
    }
}