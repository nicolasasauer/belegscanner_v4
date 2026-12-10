// Erfassungswerkzeug: liest Bonbilder mit ML Kit (im Emulator oder auf dem
// Gerät) und schreibt OCR-Fixtures im Format schemas/ocr.schema.json.
// Siehe docs/ERFASSUNG.md.
pluginManagement {
    repositories {
        google()
        mavenCentral()
        gradlePluginPortal()
    }
}
dependencyResolutionManagement {
    repositoriesMode.set(RepositoriesMode.FAIL_ON_PROJECT_REPOS)
    repositories {
        google()
        mavenCentral()
    }
}
rootProject.name = "ocr-erfassung"
include(":app")
