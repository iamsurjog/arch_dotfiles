import QtQuick
import Quickshell
import Quickshell.Io

Item {
    id: root

    // Expose both so other files can use Colors.colors.* and Colors.theme.*
    readonly property alias colors: palette
    readonly property alias theme: themeObj

    FileView {
        path: Quickshell.shellPath("colors.json")
        watchChanges: true
        blockLoading: true
        onFileChanged: reload()

        JsonAdapter {
            id: palette
            property string background: "#11111b"
            property string foreground: "#cdd6f4"
            property string cursor: "#f5e0dc"
            property string color0: "#45475a"
            property string color1: "#f38ba8"
            property string color2: "#a6e3a1"
            property string color3: "#f9e2af"
            property string color4: "#89b4fa"
            property string color5: "#f5c2e7"
            property string color6: "#94e2d5"
            property string color7: "#bac2de"
            property string color8: "#585b70"
            property string color9: "#f38ba8"
            property string color10: "#a6e3a1"
            property string color11: "#f9e2af"
            property string color12: "#89b4fa"
            property string color13: "#f5c2e7"
            property string color14: "#94e2d5"
            property string color15: "#a6adc8"
        }
    }

    QtObject {
        id: themeObj

        function fade(c, opacity) {
            return Qt.alpha(Qt.color(c), Math.max(0, Math.min(1, opacity)))
        }

        function mix(a, b, t, opacity) {
            const c1 = Qt.color(a)
            const c2 = Qt.color(b)
            const o = opacity === undefined ? 1 : Math.max(0, Math.min(1, opacity))
            return Qt.rgba(
                c1.r + (c2.r - c1.r) * t,
                c1.g + (c2.g - c1.g) * t,
                c1.b + (c2.b - c1.b) * t,
                o
            )
        }

        // --- surfaces -------------------------------------------------
        readonly property color sheet: fade(palette.background, 0.52)
        readonly property color bar: fade(palette.background, 0.82)
        readonly property color card: fade(palette.background, 0.84)
        readonly property color cardDeep: fade(palette.background, 0.68)
        readonly property color field: fade(palette.color0, 0.55)
        readonly property color raised: fade(palette.foreground, 0.06)

        // --- lines & accents -----------------------------------------
        readonly property color line: fade(palette.foreground, 0.10)
        readonly property color lineSoft: fade(palette.foreground, 0.06)
        readonly property color accent: palette.color10
        readonly property color accentSoft: fade(palette.color10, 0.28)
        readonly property color ring: fade(palette.cursor, 0.85)

        // --- text -----------------------------------------------------
        readonly property color text: palette.foreground
        readonly property color textDim: palette.color8
        readonly property color textMute: fade(palette.color8, 0.55)
    }
}
