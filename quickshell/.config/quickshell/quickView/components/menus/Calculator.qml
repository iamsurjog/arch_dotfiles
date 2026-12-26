import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io

Rectangle {
    id: calcDrawer
    width: 400
    height: contentCol.implicitHeight + 28
    radius: 16
    clip: true
    color: theme.fade(colors.background, 0.94)
    border.width: 1
    border.color: theme.line

    property string expression: ""
    property string result: ""
    property bool hasResult: result.length > 0

    onExpressionChanged: {
        if (expression.length === 0) {
            debounce.stop()
            qalcProc.running = false
            result = ""
            return
        }
        debounce.restart()
    }

    Timer {
        id: debounce
        interval: 120
        onTriggered: {
            if (qalcProc.running) qalcProc.running = false
            qalcProc.command = ["qalc", "-t", calcDrawer.expression]
            qalcProc.running = true
        }
    }

    Process {
        id: qalcProc
        stdout: StdioCollector {
            onStreamFinished: {
                const out = this.text.trim()
                calcDrawer.result = out
            }
        }
    }

    function copyResult() {
        if (!hasResult) return
        Quickshell.execDetached(["wl-copy", result])
    }

    ColumnLayout {
        id: contentCol
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.margins: 14
        spacing: 6

        // Expression preview or empty hint
        Text {
            Layout.fillWidth: true
            text: calcDrawer.expression.length > 0
                ? calcDrawer.expression
                : "Type an expression (e.g. 2+2, 5km to mi, 0xff to dec)"
            color: theme.textDim
            font.pixelSize: 13
            elide: Text.ElideLeft
        }

        // Result box
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 48
            radius: 10
            visible: calcDrawer.hasResult
            color: theme.fade(colors.color10, 0.22)
            border.width: 1
            border.color: theme.fade(colors.cursor, 0.45)

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 12
                anchors.rightMargin: 12
                spacing: 8

                Text {
                    Layout.fillWidth: true
                    text: calcDrawer.result
                    color: theme.text
                    font.pixelSize: 20
                    font.bold: true
                    elide: Text.ElideRight
                }

                Text {
                    text: "↵ copy"
                    color: theme.textDim
                    font.pixelSize: 11
                }
            }
        }
    }
}
