import QtQuick
import QtQuick.Layouts
import Quickshell.Io

Rectangle {
    id: box
    width: 300
    implicitHeight: contentCol.implicitHeight + 28
    radius: 16
    clip: true
    color: "transparent"
    gradient: Gradient {
        GradientStop { position: 0.0; color: theme.card }
        GradientStop { position: 1.0; color: theme.cardDeep }
    }
    border.width: 1
    border.color: failed ? colors.color1 : theme.line

    property bool authenticating: false
    property bool failed: false
    property bool capsLockOn: false

    signal passwordEdited(string text)
    signal submitted()

    function clear() {
        inputField.clear()
        inputField.forceActiveFocus()
    }

    Process {
        id: capsProc
        command: ["sh", "-c", "hyprctl devices -j | grep -q '\"capsLock\": true' && echo 1 || echo 0"]
        stdout: StdioCollector {
            onStreamFinished: box.capsLockOn = (this.text.trim() === "1")
        }
    }

    Timer {
        id: capsTimer
        interval: 100
        onTriggered: {
            capsProc.running = false
            capsProc.running = true
        }
    }

    Component.onCompleted: capsProc.running = true

    Behavior on border.color {
        ColorAnimation { duration: 160 }
    }

    ColumnLayout {
        id: contentCol
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.margins: 14
        spacing: 8

        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 44
            radius: 12
            color: inputField.activeFocus ? theme.field : theme.fade(colors.background, 0.55)
            border.width: 1
            border.color: {
                if (box.failed) return colors.color1
                if (inputField.activeFocus) return theme.ring
                return theme.line
            }

            Behavior on color { ColorAnimation { duration: 160 } }
            Behavior on border.color { ColorAnimation { duration: 160 } }

            TextInput {
                id: inputField
                anchors.fill: parent
                anchors.leftMargin: 14
                anchors.rightMargin: 14
                verticalAlignment: TextInput.AlignVCenter
                horizontalAlignment: TextInput.AlignHCenter
                color: theme.text
                font.pixelSize: 16
                echoMode: TextInput.Password
                focus: true
                enabled: !box.authenticating

                cursorVisible: false
                cursorDelegate: Item {}

                Keys.onPressed: event => {
                    if (event.key === Qt.Key_CapsLock) capsTimer.restart()
                }
                Keys.onReleased: event => {
                    if (event.key === Qt.Key_CapsLock) capsTimer.restart()
                }

                onTextChanged: box.passwordEdited(text)
                onAccepted: {
                    if (text.length > 0) box.submitted()
                }
            }

            Text {
                anchors.centerIn: parent
                text: box.authenticating ? "Unlocking..." : "Enter password..."
                color: theme.textMute
                font.pixelSize: 14
                visible: inputField.text.length === 0
            }
        }

        Text {
            Layout.alignment: Qt.AlignHCenter
            visible: box.capsLockOn
            text: "CAPS LOCK IS ON"
            color: colors.color3
            font.pixelSize: 11
            font.bold: true
        }

        Text {
            Layout.alignment: Qt.AlignHCenter
            visible: box.failed
            text: "Password wrong"
            color: colors.color1
            font.pixelSize: 12
        }
    }
}
