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

// Prefer tilawa_sdk's newer onnxruntime-android libonnxruntime.so over sherpa_onnx's older copy.
subprojects {
    if (name.startsWith("sherpa_onnx_android")) {
        afterEvaluate {
            extensions.findByName("android")?.let { ext ->
                val packaging = ext.javaClass.getMethod("getPackaging").invoke(ext)
                val jniLibs = packaging.javaClass.getMethod("getJniLibs").invoke(packaging)
                @Suppress("UNCHECKED_CAST")
                val excludes = jniLibs.javaClass.getMethod("getExcludes").invoke(jniLibs) as MutableSet<String>
                excludes.add("**/libonnxruntime.so")
            }
        }
    }
}
