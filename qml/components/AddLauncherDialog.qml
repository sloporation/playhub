import QtQuick
import QtQuick.Layouts
import Playhub
import Playhub.Backend

AppDialog {
    id: root

    title: "Add a launcher"
    actionText: ""
    cancelText: "Close"

    component LauncherRow: RowLayout {
        property string name
        property string status

        Layout.fillWidth: true
        Layout.preferredHeight: 44

        Text {
            Layout.fillWidth: true
            text: parent.name
            color: Theme.text
            font.pixelSize: 17
            font.weight: Font.DemiBold
        }
        Text {
            text: parent.status
            color: Theme.textMuted
            font.pixelSize: 15
        }
    }

    contentItem: ColumnLayout {
        spacing: 0

        Repeater {
            model: GameLibrary.sources.filter(source => source.sourceId !== "custom")

            LauncherRow {
                required property var modelData
                name: modelData.name
                status: "Added, " + modelData.count + " games"
            }
        }
        Repeater {
            model: ["Epic Games", "EA app"]

            LauncherRow {
                required property string modelData
                name: modelData
                status: "Not supported yet"
            }
        }
        Item { Layout.preferredHeight: 16 }
    }
}
