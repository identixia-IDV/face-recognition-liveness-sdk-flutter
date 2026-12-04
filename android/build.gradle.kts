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

// camera_android_camerax compiles against camera-core annotations that need
// androidx.concurrent.futures.CallbackToFutureAdapter on the javac classpath.
subprojects {
    pluginManager.withPlugin("com.android.library") {
        dependencies.add("implementation", "androidx.concurrent:concurrent-futures:1.2.0")
    }
    pluginManager.withPlugin("com.android.application") {
        dependencies.add("implementation", "androidx.concurrent:concurrent-futures:1.2.0")
    }
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
