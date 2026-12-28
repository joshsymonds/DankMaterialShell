import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.Widgets

// Full-screen shader-driven wallpaper. Reads uniforms from
// SceneStateService.scenes.wallpaper.{data,harness} — that singleton
// is the live source of truth, edited in-memory by the scene editor.
// Every property here is a direct binding on the service, so editor
// changes propagate to the GPU as fast as QML can rebind (no file
// round-trip).

Variants {
    model: Quickshell.screens

    PanelWindow {
        id: shaderWallpaperWindow

        required property var modelData
        screen: modelData

        WlrLayershell.layer: WlrLayer.Background
        WlrLayershell.exclusionMode: ExclusionMode.Ignore

        anchors.top: true
        anchors.bottom: true
        anchors.left: true
        anchors.right: true

        color: "transparent"

        HexrainWallpaper {
            anchors.fill: parent
            modelData: shaderWallpaperWindow.modelData
        }
    }
}
