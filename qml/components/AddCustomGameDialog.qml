import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Playhub
import Playhub.Backend

AppDialog {
    id: root

    signal gameAdded(string gameId)

    readonly property var runners: [
        { name: "Bash script", hint: "~/Games/my-game/start.sh" },
        { name: "Native Linux program", hint: "~/Games/my-game/game" },
        { name: "Wine", hint: "~/Games/my-game/game.exe" },
        { name: "Proton", hint: "~/Games/my-game/game.exe" }
    ]
    property int runner: 0

    title: "Add a custom game"
    actionText: "Add game"
    canSubmit: nameField.text.trim() !== "" && commandField.text.trim() !== ""

    onOpened: {
        nameField.clear()
        commandField.clear()
        runner = 0
        nameField.forceActiveFocus()
    }
    onSubmitted: {
        const gameId = CustomGames.addGame(nameField.text, runners[runner].name, commandField.text)
        close()
        gameAdded(gameId)
    }

    component Label: Text {
        color: Theme.textMuted
        font.pixelSize: 14
    }

    contentItem: ColumnLayout {
        spacing: 8

        Label { text: "Name" }
        AppField {
            id: nameField
            Layout.fillWidth: true
        }

        Label {
            Layout.topMargin: 8
            text: "Run it with"
        }
        GridLayout {
            Layout.fillWidth: true
            columns: 2
            columnSpacing: 8
            rowSpacing: 8

            Repeater {
                model: root.runners

                AppButton {
                    id: choice

                    required property var modelData
                    required property int index
                    readonly property bool selected: root.runner === index

                    Layout.fillWidth: true
                    Layout.preferredWidth: 1
                    text: modelData.name
                    font.weight: selected ? Font.DemiBold : Font.Normal
                    onClicked: root.runner = index

                    background: Rectangle {
                        radius: Theme.radius
                        color: choice.selected || choice.hovered ? Theme.surfaceHover : Theme.surface
                        border.width: choice.selected || choice.visualFocus ? 2 : 1
                        border.color: choice.selected ? Theme.accent
                                    : choice.visualFocus ? Theme.text : Theme.line
                    }
                }
            }
        }

        Label {
            Layout.topMargin: 8
            text: "File to run"
        }
        AppField {
            id: commandField
            Layout.fillWidth: true
            Layout.bottomMargin: 16
            placeholderText: root.runners[root.runner].hint
            onAccepted: if (root.canSubmit) root.submitted()
        }
    }
}
