import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Playhub

AbstractButton {
    id: root

    property string iconName
    property int count: -1
    property bool selected: false
    property bool quiet: false

    implicitHeight: 38
    leftPadding: 12
    rightPadding: 12
    hoverEnabled: true
    HoverHandler { cursorShape: Qt.PointingHandCursor }

    background: Rectangle {
        radius: Theme.radius
        color: root.selected ? Theme.surfaceHover : root.hovered ? Theme.surface : "transparent"
        border.width: root.visualFocus ? 2 : 0
        border.color: Theme.accent
    }

    contentItem: RowLayout {
        spacing: 10

        Image {
            source: Theme.icon(root.iconName)
            sourceSize: Qt.size(36, 36)
            Layout.preferredWidth: 18
            Layout.preferredHeight: 18
            opacity: root.selected ? 1 : 0.65
        }

        Text {
            Layout.fillWidth: true
            text: root.text
            color: root.selected || !root.quiet ? Theme.text : Theme.textMuted
            font.pixelSize: 15
            font.weight: root.selected ? Font.DemiBold : Font.Normal
            elide: Text.ElideRight
        }

        Text {
            visible: root.count >= 0
            text: root.count
            color: Theme.textMuted
            font.pixelSize: 13
        }
    }
}
