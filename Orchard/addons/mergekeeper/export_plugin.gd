@tool
extends EditorExportPlugin
## The Android plugin (android_plugin/, built to bin/mergekeeper-release.aar) and the Google
## libraries it uses. Keep the versions in step with android_plugin/build.gradle.

const DEPENDENCIES = [
    "com.android.billingclient:billing:9.2.1",
    "com.google.android.gms:play-services-ads:25.6.0",
    "com.google.android.ump:user-messaging-platform:4.0.0",
    "com.google.firebase:firebase-analytics:24.0.0",
    "com.google.android.play:review:2.0.2",
    "com.google.android.play:app-update:2.1.0",
    "androidx.core:core:1.13.1",
]

func _get_name():
    return "MergeKeeper"

func _supports_platform(platform):
    return platform is EditorExportPlatformAndroid

func _get_android_libraries(platform, debug):
    return PackedStringArray(["mergekeeper/bin/mergekeeper-release.aar"])

func _get_android_dependencies(platform, debug):
    return PackedStringArray(DEPENDENCIES)
