import QtQuick
import QtQuick.Controls
import Playhub

ComboBox {
    id: root

    implicitHeight: 40
    font.pixelSize: 15
    HoverHandler { cursorShape: Qt.PointingHandCursor }

    background: Rectangle {
        radius: Theme.radius
        color: root.hovered ? Theme.surfaceHover : Theme.surface
        border.width: root.visualFocus ? 2 : 1
        border.color: root.visualFocus ? Theme.accent : Theme.line
    }
    contentItem: Text {
        leftPadding: 12
        text: root.displayText
        color: Theme.text
        font: root.font
        verticalAlignment: Text.AlignVCenter
    }
    indicator: Image {
        x: root.width - width - 10
        anchors.verticalCenter: parent.verticalCenter
        source: Theme.icon("back")
        sourceSize: Qt.size(32, 32)
        width: 16
        height: 16
        rotation: -90
        opacity: 0.65
    }
    delegate: ItemDelegate {
        id: option
        required property var modelData
        required property int index
        width: root.width
        height: 38
        highlighted: root.highlightedIndex === index
        background: Rectangle {
            color: option.highlighted ? Theme.surfaceHover : Theme.surface
        }
        contentItem: Text {
            leftPadding: 4
            text: root.textRole ? option.modelData[root.textRole] : option.modelData
            color: Theme.text
            font.pixelSize: 15
            verticalAlignment: Text.AlignVCenter
        }
    }
}
