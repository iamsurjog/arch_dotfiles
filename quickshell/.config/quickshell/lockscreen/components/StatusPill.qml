import QtQuick
import QtQuick.Layouts
import Quickshell.Services.UPower

Rectangle {
    id: statusPill
    implicitWidth: row.implicitWidth + 24
    implicitHeight: 36
    radius: 12
    color: theme.bar
    border.width: 1
    border.color: theme.line

    readonly property var bat: UPower.displayDevice
    readonly property int pct: bat && bat.ready ? Math.round(bat.percentage * 100) : 0
    readonly property bool charging: bat && (bat.state === UPowerDeviceState.Charging || bat.state === UPowerDeviceState.FullyCharged)

    RowLayout {
        id: row
        anchors.centerIn: parent
        spacing: 8

        Text {
            visible: statusPill.bat && statusPill.bat.ready
            text: (statusPill.charging ? "⚡ " : "") + statusPill.pct + "%"
            color: statusPill.charging ? theme.accent : theme.text
            font.pixelSize: 13
            font.bold: true
        }
    }
}
