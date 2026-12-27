import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Playhub
import Playhub.Backend

Rectangle {
    id: root

    required property string view
    required property int openShop

    signal libraryRequested(string sourceId)
    signal shopRequested(int index)
    signal addGameRequested()
    signal addShopRequested()

    component Heading: Text {
        Layout.leftMargin: 12
        Layout.topMargin: 22
        Layout.bottomMargin: 4
        color: Theme.textMuted
        font.pixelSize: 13
        font.weight: Font.Medium
    }

    implicitWidth: 224
    color: Theme.sidebar

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 12
        spacing: 2

        Text {
            Layout.leftMargin: 12
            Layout.topMargin: 8
            text: "Playhub"
            color: Theme.text
            font.family: Theme.displayFont
            font.pixelSize: 32
            font.weight: Font.DemiBold
        }

        Heading { text: "Library" }

        SideBarItem {
            Layout.fillWidth: true
            iconName: "library"
            text: "All games"
            count: GameLibrary.count
            selected: root.view !== "shop" && LibraryFilter.sourceId === ""
            onClicked: root.libraryRequested("")
        }

        Repeater {
            model: GameLibrary.sources

            SideBarItem {
                required property var modelData

                Layout.fillWidth: true
                iconName: modelData.sourceId
                text: modelData.name
                count: modelData.count
                selected: root.view !== "shop" && LibraryFilter.sourceId === modelData.sourceId
                onClicked: root.libraryRequested(modelData.sourceId)
            }
        }

        SideBarItem {
            Layout.fillWidth: true
            iconName: "plus"
            text: "Add a custom game"
            quiet: true
            onClicked: root.addGameRequested()
        }

        Heading { text: "Shopfronts" }

        Repeater {
            model: ShopCatalog.shopfronts

            SideBarItem {
                required property var modelData
                required property int index

                Layout.fillWidth: true
                iconName: "shop"
                text: modelData.name
                selected: root.view === "shop" && root.openShop === index
                onClicked: root.shopRequested(index)
            }
        }

        SideBarItem {
            Layout.fillWidth: true
            iconName: "plus"
            text: "Add a shopfront"
            quiet: true
            onClicked: root.addShopRequested()
        }

        Item { Layout.fillHeight: true }

        Text {
            Layout.fillWidth: true
            Layout.margins: 12
            text: "Mockup with sample games. Nothing is launched, installed or bought."
            color: Theme.textMuted
            font.pixelSize: 12
            wrapMode: Text.WordWrap
        }
    }
}
