import QtQuick
import QtQuick.Layouts
import Quickshell.Io

Rectangle {
    id: quoteBox
    width: 320
    implicitHeight: col.implicitHeight + 28
    radius: 16
    color: "transparent"
    gradient: Gradient {
        GradientStop { position: 0.0; color: theme.card }
        GradientStop { position: 1.0; color: theme.cardDeep }
    }
    border.width: 1
    border.color: theme.line
    visible: quote.length > 0

    property string cmd: ""
    property string quote: ""

    Process {
        id: quoteProc
        command: ["sh", "-c", quoteBox.cmd]
        running: quoteBox.cmd.length > 0
        stdout: StdioCollector {
            onStreamFinished: quoteBox.quote = this.text.trim()
        }
    }

    ColumnLayout {
        id: col
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.margins: 14

        Text {
            Layout.fillWidth: true
            text: quoteBox.quote
            color: theme.text
            font.pixelSize: 13
            font.italic: true
            wrapMode: Text.WordWrap
        }
    }
}
