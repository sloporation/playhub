import QtQuick
import QtQuick.Controls
import Playhub

Button {
    id: root

    property bool primary: false
    property bool quiet: false // no box until hovered, for bars
    property string iconName

    implicitHeight: 42
    leftPadding: 18
    rightPadding: 18
    font.pixelSize: 15
    font.weight: Font.DemiBold
    hoverEnabled: true
    opacity: enabled ? 1 : 0.6
    HoverHandler { cursorShape: Qt.PointingHandCursor }

    background: Rectangle {
        radius: Theme.radius
        color: root.primary ? (root.hovered ? Theme.accentHover : Theme.accent)
                            : root.hovered ? Theme.surfaceHover
             : root.quiet ? "transparent" : Theme.surface
        border.width: root.visualFocus ? 2 : root.primary || root.quiet ? 0 : 1
        border.color: root.visualFocus ? Theme.text : Theme.line
    }

    contentItem: Item {
        implicitWidth: row.implicitWidth
        implicitHeight: row.implicitHeight

        Row {
            id: row
            anchors.centerIn: parent
            spacing: 8

            Image {
                visible: root.iconName !== ""
                anchors.verticalCenter: parent.verticalCenter
                source: visible ? Theme.icon(root.iconName + (root.primary ? "-dark" : "")) : ""
                sourceSize: Qt.size(40, 40)
                width: 20
                height: 20
            }

            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: root.text
                font: root.font
                color: root.primary ? Theme.accentText : Theme.text
            }
        }
    }
}
