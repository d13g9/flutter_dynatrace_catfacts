plugins {
    id("com.dynatrace.instrumentation") version "8.345.1.1003"
}
extra["dynatrace.instrumentationFlavor"] = "flutter"
configure<com.dynatrace.tools.android.dsl.DynatraceExtension> {
	configurations {
		create("sampleConfig") {
			autoStart {
				applicationId("669ae313-3e00-4a08-b93d-edae8f351b4c")
				beaconUrl("https://bf39977uaa.bf-sprint.dynatracelabs.com/mbeacon")
			}
			userOptIn(true)
			agentBehavior {
				startupLoadBalancing(true)
				startupWithGrailEnabled(true)
			}
			sessionReplay.enabled(true)
		}
	}
}
subprojects {
    afterEvaluate {
        if (name == "dynatrace_flutter_plugin") {
            extensions.configure<com.android.build.gradle.LibraryExtension>("android") {
                namespace = "com.dynatrace.flutter.plugin"
            }
        }
    }
}
allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

val newBuildDir: Directory = rootProject.layout.buildDirectory.dir("../../build").get()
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