allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

val newBuildDir: Directory =
    rootProject.layout.buildDirectory
        .dir("../../build")
        .get()
rootProject.layout.buildDirectory.value(newBuildDir)

subprojects {
    val newSubprojectBuildDir: Directory = newBuildDir.dir(project.name)
    project.layout.buildDirectory.value(newSubprojectBuildDir)
}
subprojects {
    project.evaluationDependsOn(":app")
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
//plugins {
//    // If you have other plugins here, keep them
//    // id("com.android.application") version "8.5.0" apply false   // example, adjust to your AGP version
//    // id("org.jetbrains.kotlin.android") version "2.0.20" apply false  // example
//
//    // Add Chaquopy plugin here (apply false = don't apply to root, only to app module)
//    // Removed Python plugin since we're using TensorFlow Lite instead
//}

//allprojects {
//    repositories {
//        google()
//        mavenCentral()
        // Usually not needed anymore, but add if you get resolution errors for snapshots/pre-releases
        // maven { url = uri("https://chaquo.com/maven") }