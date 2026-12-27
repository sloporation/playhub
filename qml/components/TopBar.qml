import QtQuick
import QtQuick.Controls
import Playhub

Rectangle {
    id: root

    required property var tabs // [{ key, name }], left to right
    required property string current

    signal tabRequested(string key)

    implicitHeight: 64
    color: Theme.bar

    Text {
        id: wordmark
        x: Theme.pageMargin
        anchors.verticalCenter: parent.verticalCenter
        text: "Playhub"
        color: Theme.text
        font.family: Theme.displayFont
        font.pixelSize: 30
        font.weight: Font.DemiBold
    }

    Row {
        anchors.left: wordmark.right
        anchors.leftMargin: 32
        height: parent.height

        Repeater {
            model: root.tabs

            AbstractButton {
                id: tab

                required property var modelData
                readonly property bool selected: root.current === modelData.key

                height: root.height
                leftPadding: 20
                rightPadding: 20
                text: modelData.name
                hoverEnabled: true
                Accessible.role: Accessible.PageTab
                onClicked: root.tabRequested(modelData.key)
                HoverHandler { cursorShape: Qt.PointingHandCursor }

                contentItem: Text {
                    text: tab.text
                    color: tab.selected || tab.hovered ? Theme.text : Theme.textMuted
                    font.pixelSize: 19
                    font.weight: Font.DemiBold
                    verticalAlignment: Text.AlignVCenter
                }
                background: Item {
                    Rectangle {
                        anchors.bottom: parent.bottom
                        x: 20
                        width: parent.width - 40
                        height: 4
                        color: Theme.accent
                        visible: tab.selected
                    }
                    Rectangle {
                        anchors.fill: parent
                        anchors.margins: 8
                        radius: Theme.radius
                        color: "transparent"
                        border.width: 2
                        border.color: Theme.accent
                        visible: tab.visualFocus
                    }
                }
            }
        }
    }
}
