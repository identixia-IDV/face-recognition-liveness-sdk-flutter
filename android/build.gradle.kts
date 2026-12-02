allprojects {
    repositories {
        google()
        mavenCentral()
        maven {
            name = "IdentixiaPackages"
            url = uri(
                System.getenv("IDENTIXIA_PACKAGES_URL")
                    ?: "https://maven.pkg.github.com/identixia-IDV/facesdk-android",
            )
            credentials {
                username = findProperty("gpr.user") as String? ?: System.getenv("GPR_USER")
                password = findProperty("gpr.key") as String? ?: System.getenv("GPR_KEY")
            }
        }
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
