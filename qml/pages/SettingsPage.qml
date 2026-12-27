import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Playhub
import Playhub.Backend

Flickable {
    id: root

    signal addLauncherRequested()
    signal addShopRequested()

    component Heading: Text {
        color: Theme.text
        font.family: Theme.displayFont
        font.pixelSize: 30
        font.weight: Font.DemiBold
    }

    component SettingRow: Rectangle {
        id: row

        property string name
        property string detail
        default property alias actions: actionRow.data

        Layout.fillWidth: true
        implicitHeight: 68
        color: Theme.surface

        ColumnLayout {
            anchors.left: parent.left
            anchors.right: actionRow.left
            anchors.margins: 20
            anchors.verticalCenter: parent.verticalCenter
            spacing: 2

            Text {
                Layout.fillWidth: true
                text: row.name
                color: Theme.text
                font.pixelSize: 17
                font.weight: Font.DemiBold
                elide: Text.ElideRight
                textFormat: Text.PlainText
            }
            Text {
                Layout.fillWidth: true
                text: row.detail
                color: Theme.textMuted
                font.pixelSize: 14
                elide: Text.ElideRight
                textFormat: Text.PlainText
            }
        }
        Row {
            id: actionRow
            anchors.right: parent.right
            anchors.rightMargin: 13
            anchors.verticalCenter: parent.verticalCenter
        }
    }

    contentHeight: content.implicitHeight + Theme.pageMargin * 2
    boundsBehavior: Flickable.StopAtBounds
    ScrollBar.vertical: ScrollBar {}

    ColumnLayout {
        id: content
        x: Theme.pageMargin
        y: Theme.pageMargin
        width: Math.min(760, root.width - Theme.pageMargin * 2)
        spacing: 8

        Heading {
            Layout.bottomMargin: 6
            text: "Launchers"
        }
        Repeater {
            model: GameLibrary.sources

            SettingRow {
                required property var modelData
                name: modelData.name
                detail: modelData.count + " games in your library"
            }
        }
        AppButton {
            Layout.topMargin: 6
            iconName: "plus"
            text: "Add a launcher"
            onClicked: root.addLauncherRequested()
        }

        Heading {
            Layout.topMargin: 32
            Layout.bottomMargin: 6
            text: "Shopfronts"
        }
        Repeater {
            model: ShopCatalog.shopfronts

            SettingRow {
                required property var modelData
                required property int index
                name: modelData.name
                detail: modelData.url

                AppButton {
                    text: "Remove"
                    Accessible.name: "Remove " + modelData.name
                    onClicked: ShopCatalog.removeShopfront(index)
                }
            }
        }
        AppButton {
            Layout.topMargin: 6
            iconName: "plus"
            text: "Add a shopfront"
            onClicked: root.addShopRequested()
        }
    }
}
