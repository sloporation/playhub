import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Playhub
import Playhub.Backend

Item {
    id: root

    property var shop: null
    readonly property var products: shop?.products ?? []
    readonly property var featured: products.length > 0 ? products[0] : null

    signal message(string text)

    onShopChanged: page.contentY = 0

    function buy(product) {
        message("Buying isn't connected in this mockup, so " + product.title + " stays in the shop.")
    }

    Flickable {
        id: page
        anchors.fill: parent
        contentHeight: content.implicitHeight + Theme.pageMargin * 2
        boundsBehavior: Flickable.StopAtBounds
        ScrollBar.vertical: ScrollBar {}

        ColumnLayout {
            id: content
            x: Theme.pageMargin
            y: Theme.pageMargin
            width: page.width - Theme.pageMargin * 2
            spacing: 20

            RowLayout {
                Layout.fillWidth: true
                spacing: 14

                Text {
                    text: root.shop?.name ?? ""
                    color: Theme.text
                    font.family: Theme.displayFont
                    font.pixelSize: 36
                    font.weight: Font.DemiBold
                    textFormat: Text.PlainText
                }
                Text {
                    Layout.fillWidth: true
                    Layout.alignment: Qt.AlignBaseline
                    text: root.shop?.url ?? ""
                    color: Theme.textMuted
                    font.pixelSize: 14
                    elide: Text.ElideRight
                    textFormat: Text.PlainText
                }
            }

            Text {
                visible: root.products.length === 0
                Layout.fillWidth: true
                text: "This shopfront is in your sidebar, but the mockup doesn't connect to real addresses, so there is nothing to show."
                color: Theme.textMuted
                font.pixelSize: 16
                wrapMode: Text.WordWrap
            }

            Item {
                visible: root.featured !== null
                Layout.fillWidth: true
                Layout.preferredHeight: 340
                clip: true

                Image {
                    anchors.fill: parent
                    source: root.featured ? Theme.art(root.featured.artwork) : ""
                    sourceSize.width: 2000
                    fillMode: Image.PreserveAspectCrop
                }
                Rectangle {
                    width: Math.min(640, parent.width)
                    height: parent.height
                    gradient: Gradient {
                        orientation: Gradient.Horizontal
                        GradientStop { position: 0; color: "#F0101819" }
                        GradientStop { position: 0.5; color: "#C8101819" }
                        GradientStop { position: 1; color: "#00101819" }
                    }
                }
                ColumnLayout {
                    anchors.left: parent.left
                    anchors.bottom: parent.bottom
                    anchors.margins: 28
                    width: Math.min(300, parent.width - 56)
                    spacing: 8

                    Text {
                        text: root.featured?.title ?? ""
                        color: Theme.text
                        font.family: Theme.displayFont
                        font.pixelSize: 52
                        font.weight: Font.DemiBold
                    }
                    Text {
                        Layout.fillWidth: true
                        text: root.featured?.blurb ?? ""
                        color: Theme.text
                        font.pixelSize: 16
                        lineHeight: 1.3
                        wrapMode: Text.WordWrap
                    }
                    AppButton {
                        readonly property bool owned: root.featured !== null
                                                      && GameLibrary.ownsTitle(root.featured.title)

                        Layout.topMargin: 10
                        implicitHeight: 48
                        font.pixelSize: 17
                        primary: !owned
                        enabled: !owned
                        text: owned ? "In your library" : "Buy for " + (root.featured?.price ?? "")
                        onClicked: root.buy(root.featured)
                    }
                }
            }

            GridLayout {
                Layout.fillWidth: true
                columns: Math.max(2, Math.floor(content.width / 300))
                columnSpacing: 20
                rowSpacing: 20

                Repeater {
                    model: root.products.slice(1)

                    ProductCard {
                        required property var modelData

                        Layout.fillWidth: true
                        Layout.preferredWidth: 1
                        product: modelData
                        owned: GameLibrary.ownsTitle(modelData.title)
                        onBuyRequested: root.buy(modelData)
                    }
                }
            }
        }
    }
}
