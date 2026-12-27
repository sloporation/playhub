import QtQuick
import Playhub

Rectangle {
    id: root

    function show(text) {
        label.text = text
        opacity = 1
        timer.restart()
    }

    width: label.implicitWidth + 40
    height: 46
    radius: Theme.radius
    color: Theme.text
    opacity: 0
    visible: opacity > 0
    Behavior on opacity { NumberAnimation { duration: 150 } }

    Text {
        id: label
        anchors.centerIn: parent
        color: Theme.background
        font.pixelSize: 15
        font.weight: Font.Medium
    }
    Timer {
        id: timer
        interval: 3500
        onTriggered: root.opacity = 0
    }
}
