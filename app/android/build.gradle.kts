allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

// Pin every module to one JVM target, Java and Kotlin together.
//
// This block MUST stay above the `evaluationDependsOn(":app")` below. That call
// evaluates each subproject immediately, and anything registered afterwards is
// too late to take effect -- configuring this later fails outright with
// "Cannot run Project.afterEvaluate(Action) when the project is already
// evaluated" or "The value for property 'languageVersion' is final".
//
// Why it is needed: Flutter's plugins disagree about their Java target
// (camera_android_camerax ships 17, tflite_flutter ships 11), and the JDK on
// this machine is 26 -- newer than this AGP/Kotlin pair expects, with no JDK 17
// installed to fall back to. Left alone the build fails with "Inconsistent
// JVM-target compatibility detected for tasks 'compileReleaseJavaWithJavac'
// and 'compileReleaseKotlin'".
subprojects {
    plugins.withId("com.android.library") {
        extensions.configure<com.android.build.gradle.LibraryExtension> {
            compileOptions {
                sourceCompatibility = JavaVersion.VERSION_17
                targetCompatibility = JavaVersion.VERSION_17
            }
        }
    }
    // tflite_flutter pins its own compileOptions inside its build.gradle, which
    // runs after the block above and overwrites it -- it stays on Java 11 while
    // every other module moves to 17. Rather than fight it, match Kotlin to the
    // Java target that module actually ends up with.
    val javaTarget =
        if (name == "tflite_flutter") org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_11
        else org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17

    tasks.withType<
        org.jetbrains.kotlin.gradle.tasks.KotlinCompile>().configureEach {
        compilerOptions {
            jvmTarget.set(javaTarget)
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
