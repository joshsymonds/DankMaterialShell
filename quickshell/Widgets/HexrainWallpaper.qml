import QtQuick
import Quickshell
import qs.Services

Item {
    id: root
    required property var modelData
    property bool lockSurface: false

    readonly property var sceneData:    SceneStateService.scenes.wallpaper ? SceneStateService.scenes.wallpaper.data    : ({})
    readonly property var sceneHarness: SceneStateService.scenes.wallpaper ? SceneStateService.scenes.wallpaper.harness : ({})

    // Bounding box of every connected output in compositor coords.
    // Used to size the virtual canvas the shader paints onto, and
    // to place this window's slice within it. Recomputes on hotplug
    // because Quickshell.screens is reactive.
    readonly property var virtualBounds: {
        const screens = Quickshell.screens;
        if (!screens || screens.length === 0) {
            return { x: 0, y: 0, w: modelData.width, h: modelData.height };
        }
        let minX = Number.POSITIVE_INFINITY, minY = Number.POSITIVE_INFINITY;
        let maxX = Number.NEGATIVE_INFINITY, maxY = Number.NEGATIVE_INFINITY;
        for (let i = 0; i < screens.length; i++) {
            const s = screens[i];
            if (s.x < minX) minX = s.x;
            if (s.y < minY) minY = s.y;
            const r = s.x + s.width;
            const b = s.y + s.height;
            if (r > maxX) maxX = r;
            if (b > maxY) maxY = b;
        }
        return { x: minX, y: minY, w: maxX - minX, h: maxY - minY };
    }

    // Helpers: read a key from sceneData/sceneHarness with a fallback.
    function f(d, k, def) { return d[k] !== undefined ? d[k] : def; }

    ChromeShader {
        anchors.fill: parent
        mode: "hexrain"
        running: true

        // Drive every output from one shared clock so motion stays
        // continuous across the bezel even at mismatched refresh
        // rates. Speed is folded into the singleton.
        autoTime: false
        hsStage: WallpaperClock.stage
        // Freeze the covered desktop once the lock surface owns the picture.
        Binding on iTime {
            value: WallpaperClock.iTime
            when: root.lockSurface || WallpaperClock.stage > 2
            restoreMode: Binding.RestoreNone
        }

        // Virtual canvas = bounding box of all outputs. Each window
        // renders its own pixel slice (windowOffsetX/Y) of one big
        // shared field, including tiles turning across the bezel.
        virtualWidth:  root.virtualBounds.w
        virtualHeight: root.virtualBounds.h
        windowOffsetX: root.modelData.x - root.virtualBounds.x
        windowOffsetY: root.modelData.y - root.virtualBounds.y

        intensity:               root.f(sceneData, "intensity",              1.0)
        cellSize:                root.f(sceneData, "cellSize",               14.0)
        modeAmount:              root.f(sceneData, "modeAmount",             1.0)
        domeStrength:            root.f(sceneData, "domeStrength",           0.8)
        seamGlow:                root.f(sceneData, "seamGlow",               1.5)
        sunDriftSpeed:           root.f(sceneData, "sunDriftSpeed",          1.0)
        heightAmount:            root.f(sceneData, "heightAmount",           0.0)
        matteness:               root.f(sceneData, "matteness",              0.70)
        hexBevel:                root.f(sceneData, "hexBevel",               0.6)
        heightDriftSpeed:        root.f(sceneData, "heightDriftSpeed",       0.0)
        frontSunStrength:        root.f(sceneData, "frontSunStrength",       0.0)
        frontSunSize:            root.f(sceneData, "frontSunSize",           0.3)
        frontSunLifetime:        root.f(sceneData, "frontSunLifetime",       40.0)
        frontSunGap:             root.f(sceneData, "frontSunGap",            10.0)
        frontSunSpeed:           root.f(sceneData, "frontSunSpeed",          0.02)
        backSunSize:             root.f(sceneData, "backSunSize",            0.4)
        backSunStrength:         root.f(sceneData, "backSunStrength",        1.0)
        backSunLifetime:         root.f(sceneData, "backSunLifetime",        45.0)
        backSunGap:              root.f(sceneData, "backSunGap",             12.0)
        backSunSpeed:            root.f(sceneData, "backSunSpeed",           0.02)
        backNegSunSize:          root.f(sceneData, "backNegSunSize",         0.3)
        backNegSunStrength:      root.f(sceneData, "backNegSunStrength",     0.0)
        backNegSunLifetime:      root.f(sceneData, "backNegSunLifetime",     35.0)
        backNegSunGap:           root.f(sceneData, "backNegSunGap",          18.0)
        backNegSunSpeed:         root.f(sceneData, "backNegSunSpeed",        0.02)
        backSunPaletteSpeed:     root.f(sceneData, "backSunPaletteSpeed",    0.0)
        frontSunPaletteSpeed:    root.f(sceneData, "frontSunPaletteSpeed",   0.0)
        backSunCount:            root.f(sceneData, "backSunCount",           3)
        backNegSunCount:         root.f(sceneData, "backNegSunCount",        1)
        frontSunCount:           root.f(sceneData, "frontSunCount",          1)
        frontNegSunCount:        root.f(sceneData, "frontNegSunCount",       0)
        frontNegSunStrength:     root.f(sceneData, "frontNegSunStrength",    0.7)
        frontNegSunSize:         root.f(sceneData, "frontNegSunSize",        0.3)
        frontNegSunLifetime:     root.f(sceneData, "frontNegSunLifetime",    30.0)
        frontNegSunGap:          root.f(sceneData, "frontNegSunGap",         15.0)
        frontNegSunSpeed:        root.f(sceneData, "frontNegSunSpeed",       0.02)
        fastBackSunStrength:     root.f(sceneData, "fastBackSunStrength",    0.0)
        fastBackSunSize:         root.f(sceneData, "fastBackSunSize",        0.25)
        fastBackSunLifetime:     root.f(sceneData, "fastBackSunLifetime",    6.0)
        fastBackSunGap:          root.f(sceneData, "fastBackSunGap",         12.0)
        fastBackSunSpeed:        root.f(sceneData, "fastBackSunSpeed",       0.18)
        primaryColor:            root.f(sceneData, "colorPrimary",          "#5897e2")
        secondaryColor:          root.f(sceneData, "colorSecondary",        "#b711db")
        primaryContainerColor:   root.f(sceneData, "colorPrimaryContainer", "#171556")
        tertiaryColor:           root.f(sceneData, "colorTertiary",         "#39ff99")
        primaryNextColor:           root.f(sceneData, "colorPrimaryNext",           primaryColor)
        secondaryNextColor:         root.f(sceneData, "colorSecondaryNext",         secondaryColor)
        primaryContainerNextColor:  root.f(sceneData, "colorPrimaryContainerNext",  primaryContainerColor)
        tertiaryNextColor:          root.f(sceneData, "colorTertiaryNext",          tertiaryColor)

        flipOriginX:    root.f(sceneData, "flipOriginX",    0.0)
        flipOriginY:    root.f(sceneData, "flipOriginY",    0.0)
        flipStartTime:  root.f(sceneData, "flipStartTime",  1.0e9)
        flipPropDelay:  root.f(sceneData, "flipPropDelay",  0.08)
        flipDuration:   root.f(sceneData, "flipDuration",   0.7)
        heightRange:    root.f(sceneData, "heightRange", 7.0)
        tiltMax:        root.f(sceneData, "tiltMax", 0.12)
        tiltDriftSpeed: root.f(sceneData, "tiltDriftSpeed", 0.5)
        slabThickness:  root.f(sceneData, "slabThickness", 4.0)
        domeHeight:     root.f(sceneData, "domeHeight", 8.0)
        cameraDistance: root.f(sceneData, "cameraDistance", 5000.0)
        frontSunHeight: root.f(sceneData, "frontSunHeight", 500.0)
        grainScale:     root.f(sceneData, "grainScale", 0.3)
        grainStrength:  root.f(sceneData, "grainStrength", 0.4)
        rimGlow:        root.f(sceneData, "rimGlow", 0.8)
        keyLight:       root.f(sceneData, "keyLight", 0.6)
        scaleShadow:    root.f(sceneData, "scaleShadow", 0.7)
        seamBase:       root.f(sceneData, "seamBase", 0.3)
        occlusion:      root.f(sceneData, "occlusion", 0.6)

        speed: root.f(sceneHarness, "speed", 1.0)
    }
}
