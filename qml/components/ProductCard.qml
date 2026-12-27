import QtQuick
import QtQuick.Layouts
import Playhub

Rectangle {
    id: root

    required property var product
    property bool owned: false

    signal buyRequested()

    implicitHeight: art.height + details.implicitHeight + 32
    color: Theme.surface

    Item {
        id: art
        width: parent.width
        height: Math.round(width * 0.56)
        clip: true

        Image {
            anchors.fill: parent
            source: Theme.art(root.product.artwork)
            sourceSize.height: 640
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
        }
    }

    ColumnLayout {
        id: details
        anchors.top: art.bottom
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.margins: 16
        spacing: 4

        Text {
            Layout.fillWidth: true
            text: root.product.title
            color: Theme.text
            font.pixelSize: 18
            font.weight: Font.DemiBold
            elide: Text.ElideRight
        }
        Text {
            Layout.fillWidth: true
            text: root.product.blurb
            color: Theme.textMuted
            font.pixelSize: 14
            elide: Text.ElideRight
        }
        Text {
            Layout.fillWidth: true
            text: root.product.shops.length > 1
                  ? "Cheapest at " + root.product.shops[0] + ", sold by " + root.product.shops.length + " shops"
                  : "Sold by " + root.product.shops[0]
            color: Theme.textMuted
            font.pixelSize: 13
            elide: Text.ElideRight
        }
        RowLayout {
            Layout.fillWidth: true
            Layout.topMargin: 8
            spacing: 8

            Text {
                text: Theme.price(root.product.price)
                color: Theme.text
                font.pixelSize: 17
                font.weight: Font.DemiBold
            }
            Text {
                Layout.fillWidth: true
                text: root.product.previousPrice ? Theme.price(root.product.previousPrice) : ""
                color: Theme.textMuted
                font.pixelSize: 14
                font.strikeout: true
            }
            AppButton {
                implicitHeight: 36
                text: root.owned ? "In your library" : root.product.price === 0 ? "Get" : "Buy"
                enabled: !root.owned
                onClicked: root.buyRequested()
            }
        }
    }
}
