import Quickshell
import Quickshell.Wayland
import Quickshell.Services.Pam
import Quickshell.Services.Mpris
import QtQuick
import QtQuick.Layouts

import "components"

ShellRoot {
    id: root
    property string password: ""
    property bool authFailed: false
    signal authRejected()

    Colors { id: colorStore }
    readonly property alias colors: colorStore.colors
    readonly property alias theme: colorStore.theme

    PamContext {
        id: pam
        config: "login"

        onPamMessage: {
            if (this.responseRequired) {
                this.respond(root.password)
            }
        }

        onCompleted: result => {
            if (result === PamResult.Success) {
                lock.locked = false
                Qt.quit()
            } else {
                root.password = ""
                root.authFailed = true
                root.authRejected()
            }
        }
    }

    WlSessionLock {
        id: lock
        locked: true

        WlSessionLockSurface {
            color: colors.background

            // Wallpaper
            Image {
                anchors.fill: parent
                source: "file:///home/randomguy/Pictures/wallpaper.png"
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
                cache: false
            }

            // Dim overlay
            Rectangle {
                anchors.fill: parent
                color: theme.sheet
            }

            // Top-right battery pill
            StatusPill {
                anchors.top: parent.top
                anchors.right: parent.right
                anchors.margins: 20
            }

            // Center Clock + Password
            ColumnLayout {
                anchors.centerIn: parent
                spacing: 24

                Clock {
                    Layout.alignment: Qt.AlignHCenter
                }

                PasswordBox {
                    id: pwBox
                    Layout.alignment: Qt.AlignHCenter
                    authenticating: pam.active
                    failed: root.authFailed

                    onPasswordEdited: text => {
                        root.password = text
                        if (text.length > 0) root.authFailed = false
                    }
                    onSubmitted: pam.start()

                    Connections {
                        target: root
                        function onAuthRejected() {
                            pwBox.clear()
                        }
                    }
                }
            }

            // Bottom-left Quote
            Quote {
                anchors.left: parent.left
                anchors.bottom: parent.bottom
                anchors.margins: 24
                cmd: "jq -r '.[]' /home/randomguy/.config/quickshell/lockscreen/quotes.json | shuf -n 1" 
            }

            // Bottom-right Music player
            Music {
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                anchors.margins: 24
                width: 340
                visible: Mpris.players.values.length > 0
            }
        }
    }
}
