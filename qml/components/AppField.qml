import QtQuick
import QtQuick.Controls
import Playhub

TextField {
    id: root

    property string iconName

    implicitHeight: 40
    leftPadding: iconName ? 38 : 12
    rightPadding: 12
    color: Theme.text
    placeholderTextColor: Theme.textMuted
    selectionColor: Theme.accent
    selectedTextColor: Theme.accentText
    font.pixelSize: 15
    verticalAlignment: TextInput.AlignVCenter

    background: Rectangle {
        radius: Theme.radius
        color: Theme.surface
        border.width: root.activeFocus ? 2 : 1
        border.color: root.activeFocus ? Theme.accent : Theme.line

        Image {
            visible: root.iconName !== ""
            x: 11
            anchors.verticalCenter: parent.verticalCenter
            source: visible ? Theme.icon(root.iconName) : ""
            sourceSize: Qt.size(36, 36)
            width: 18
            height: 18
            opacity: 0.65
        }
    }
}
