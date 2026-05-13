allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

val newBuildDir: Directory = rootProject.layout.buildDirectory.dir("../../build").get()
rootProject.layout.buildDirectory.value(newBuildDir)

subprojects {
    // Only redirect build dir for subprojects on the same drive as the root project.
    // External pub-cache plugins may live on a different drive (e.g. C:) and
    // cross-drive relative paths break AGP task configuration.
    val rootDrive = rootProject.projectDir.absolutePath.substringBefore("\\").lowercase()
    val subDrive  = project.projectDir.absolutePath.substringBefore("\\").lowercase()
    if (rootDrive == subDrive) {
        val newSubprojectBuildDir: Directory = newBuildDir.dir(project.name)
        project.layout.buildDirectory.value(newSubprojectBuildDir)
    }
}

subprojects {
    project.evaluationDependsOn(":app")
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
