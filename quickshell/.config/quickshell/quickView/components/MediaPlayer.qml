import QtQuick
import QtQuick.Layouts
import Quickshell.Services.Mpris

Rectangle {
    id: media
    radius: 16
    clip: true
    color: "transparent"
    gradient: Gradient {
        GradientStop {
            position: 0.0
            color: theme.card
        }
        GradientStop {
            position: 1.0
            color: theme.cardDeep
        }
    }
    border.width: 1
    border.color: theme.line

    readonly property var players: Mpris.players.values
    property int selectedIndex: 0

    // Keep selectedIndex valid if players open or close in the background
    readonly property MprisPlayer player: {
        if (players.length === 0) return null
        if (selectedIndex >= 0 && selectedIndex < players.length) return players[selectedIndex]
        return players[0]
    }

    onPlayersChanged: {
        if (selectedIndex >= players.length) {
            selectedIndex = Math.max(0, players.length - 1)
        }
    }

    // Live position polling (MPRIS position does not auto-emit while playing)
    Timer {
        running: (media.player?.isPlaying ?? false) && (media.player?.positionSupported ?? false)
        interval: 500
        repeat: true
        onTriggered: media.player.positionChanged()
    }

    function formatTime(seconds) {
        if (!seconds || isNaN(seconds) || seconds < 0) return "0:00"
        const total = Math.floor(seconds)
        const mins = Math.floor(total / 60)
        const secs = total % 60
        return mins + ":" + (secs < 10 ? "0" : "") + secs
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 16
        spacing: 12

        // Background Player Selector Strip
        Flickable {
            Layout.fillWidth: true
            Layout.preferredHeight: 30
            contentWidth: playerRow.implicitWidth
            contentHeight: height
            clip: true
            visible: media.players.length > 0

            Row {
                id: playerRow
                spacing: 6
                height: parent.height

                Repeater {
                    model: media.players

                    Rectangle {
                        id: pill
                        height: parent.height
                        width: pillRow.implicitWidth + 20
                        radius: 10

                        property bool isSelected: index === media.selectedIndex

                        color: {
                            if (pillMouse.pressed) return theme.accent
                            if (isSelected) return theme.fade(colors.color10, 0.16)
                            if (pillMouse.containsMouse) return theme.fade(colors.foreground, 0.10)
                            return theme.fade(colors.foreground, 0.045)
                        }

                        border.width: 1
                        border.color: {
                            if (pillMouse.pressed) return theme.fade(colors.color10, 0.9)
                            if (isSelected) return theme.fade(colors.color10, 0.35)
                            if (pillMouse.containsMouse) return theme.line
                            return theme.lineSoft
                        }

                        Behavior on color { ColorAnimation { duration: 110 } }
                        Behavior on border.color { ColorAnimation { duration: 110 } }

                        Row {
                            id: pillRow
                            anchors.centerIn: parent
                            spacing: 6

                            // Small dot indicating active playback on this player
                            Rectangle {
                                width: 6
                                height: 6
                                radius: 3
                                anchors.verticalCenter: parent.verticalCenter
                                visible: modelData.isPlaying
                                color: pillMouse.pressed ? colors.background : theme.fade(colors.cursor, 1)
                            }

                            Text {
                                text: modelData.identity || "Player"
                                font.pixelSize: 12
                                font.bold: pill.isSelected
                                color: {
                                    if (pillMouse.pressed) return colors.background
                                    if (pill.isSelected) return theme.fade(colors.cursor, 1)
                                    return theme.textDim
                                }
                            }
                        }

                        MouseArea {
                            id: pillMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: media.selectedIndex = index
                        }
                    }
                }
            }
        }

        // Track Info Display Box (matches calculator top display)
        Rectangle {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.minimumHeight: 76
            radius: 12
            color: theme.fade(colors.foreground, 0.05)
            border.width: 1
            border.color: theme.line

            RowLayout {
                anchors.fill: parent
                anchors.margins: 12
                spacing: 12

                // Album Art
                Rectangle {
                    Layout.preferredWidth: 52
                    Layout.preferredHeight: 52
                    radius: 8
                    clip: true
                    color: theme.fade(colors.foreground, 0.06)
                    border.width: 1
                    border.color: theme.lineSoft
                    visible: media.player !== null

                    Image {
                        anchors.fill: parent
                        source: media.player?.trackArtUrl ?? ""
                        fillMode: Image.PreserveAspectCrop
                        asynchronous: true
                    }

                    Text {
                        anchors.centerIn: parent
                        text: "♫"
                        color: theme.textDim
                        font.pixelSize: 20
                        visible: !media.player?.trackArtUrl
                    }
                }

                // Title & Artist
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 2

                    Text {
                        Layout.fillWidth: true
                        text: media.player ? (media.player.trackTitle || "Unknown Title") : "No Media Playing"
                        color: media.player ? theme.text : theme.textDim
                        font.pixelSize: 15
                        font.bold: true
                        elide: Text.ElideRight
                    }

                    Text {
                        Layout.fillWidth: true
                        visible: media.player !== null
                        text: media.player ? (media.player.trackArtist || media.player.trackAlbum || "Unknown Artist") : ""
                        color: theme.textDim
                        font.pixelSize: 12
                        elide: Text.ElideRight
                    }
                }
            }
        }

        // Progress Bar & Timestamps
        ColumnLayout {
            Layout.fillWidth: true
            spacing: 4
            opacity: media.player ? 1.0 : 0.4

            readonly property real duration: (media.player?.lengthSupported && media.player.length > 0) ? media.player.length : 0
            readonly property real currentPos: (media.player?.positionSupported) ? media.player.position : 0
            readonly property real ratio: duration > 0 ? Math.max(0, Math.min(1, currentPos / duration)) : 0

            // Track Bar (click to seek when supported)
            Rectangle {
                id: progressTrack
                Layout.fillWidth: true
                Layout.preferredHeight: 8
                radius: 4
                color: theme.fade(colors.foreground, 0.08)
                border.width: 1
                border.color: theme.lineSoft
                clip: true

                Rectangle {
                    height: parent.height
                    width: parent.width * parent.parent.ratio
                    radius: 4
                    color: theme.fade(colors.color10, 0.85)

                    Behavior on width {
                        NumberAnimation { duration: 150 }
                    }
                }

                MouseArea {
                    anchors.fill: parent
                    enabled: (media.player?.canSeek ?? false) && parent.parent.duration > 0
                    cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                    onClicked: mouse => {
                        const targetRatio = Math.max(0, Math.min(1, mouse.x / width))
                        const targetPos = targetRatio * parent.parent.duration
                        media.player.seek(targetPos - media.player.position)
                    }
                }
            }

            RowLayout {
                Layout.fillWidth: true

                Text {
                    text: media.formatTime(parent.parent.currentPos)
                    color: theme.textDim
                    font.pixelSize: 11
                }

                Item { Layout.fillWidth: true }

                Text {
                    text: media.formatTime(parent.parent.duration)
                    color: theme.textDim
                    font.pixelSize: 11
                }
            }
        }

        // Transport Controls (Previous / Play-Pause / Next)
        RowLayout {
            Layout.fillWidth: true
            Layout.preferredHeight: 46
            spacing: 8

            Repeater {
                model: [
                    {
                        label: "⏮",
                        isPrimary: false,
                        enabled: media.player?.canGoPrevious ?? false,
                        action: () => media.player.previous()
                    },
                    {
                        label: (media.player?.isPlaying ?? false) ? "⏸" : "▶",
                        isPrimary: true,
                        enabled: media.player?.canTogglePlaying ?? false,
                        action: () => media.player.togglePlaying()
                    },
                    {
                        label: "⏭",
                        isPrimary: false,
                        enabled: media.player?.canGoNext ?? false,
                        action: () => media.player.next()
                    }
                ]

                Rectangle {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    radius: 12
                    opacity: modelData.enabled ? 1.0 : 0.35

                    color: {
                        if (btnMouse.pressed && modelData.enabled) return theme.accent
                        if (btnMouse.containsMouse && modelData.enabled) return theme.fade(colors.foreground, 0.10)
                        if (modelData.isPrimary) return theme.fade(colors.color10, 0.16)
                        return theme.fade(colors.foreground, 0.045)
                    }

                    border.width: 1
                    border.color: {
                        if (btnMouse.pressed && modelData.enabled) return theme.fade(colors.color10, 0.9)
                        if (modelData.isPrimary) return theme.fade(colors.color10, 0.35)
                        if (btnMouse.containsMouse && modelData.enabled) return theme.line
                        return theme.lineSoft
                    }

                    Behavior on color { ColorAnimation { duration: 110 } }
                    Behavior on border.color { ColorAnimation { duration: 110 } }

                    Text {
                        anchors.centerIn: parent
                        text: modelData.label
                        font.pixelSize: 18
                        font.bold: true
                        color: {
                            if (btnMouse.pressed && modelData.enabled) return colors.background
                            if (modelData.isPrimary) return theme.fade(colors.cursor, 1)
                            return theme.text
                        }
                    }

                    MouseArea {
                        id: btnMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        enabled: modelData.enabled
                        cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                        onClicked: modelData.action()
                    }
                }
            }
        }
    }
}
