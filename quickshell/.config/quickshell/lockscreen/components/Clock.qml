import QtQuick
import QtQuick.Layouts
import Quickshell

ColumnLayout {
    id: clockRoot
    spacing: 4

    SystemClock {
        id: sysClock
        precision: SystemClock.Minutes
    }

    Text {
        Layout.alignment: Qt.AlignHCenter
        text: Qt.formatDateTime(sysClock.date, "hh:mm AP")
        color: theme.text
        font.pixelSize: 64
        font.bold: true
    }

    Text {
        Layout.alignment: Qt.AlignHCenter
        text: Qt.formatDateTime(sysClock.date, "dddd, MMM d")
        color: theme.textDim
        font.pixelSize: 16
        font.weight: Font.Medium
    }
}
