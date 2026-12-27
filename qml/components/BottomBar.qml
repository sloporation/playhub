import QtQuick
import Playhub

// Stays put at the bottom of a page while its content scrolls.
Rectangle {
    default property alias actions: row.data

    implicitHeight: 54
    color: Theme.bar

    Row {
        id: row
        anchors.left: parent.left
        anchors.leftMargin: Theme.pageMargin - 18
        anchors.verticalCenter: parent.verticalCenter
        spacing: 8
    }

    Text {
        anchors.right: parent.right
        anchors.rightMargin: Theme.pageMargin
        anchors.verticalCenter: parent.verticalCenter
        text: "Mockup with sample games"
        color: Theme.textMuted
        font.pixelSize: 13
    }
}
