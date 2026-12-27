import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Playhub
import Playhub.Backend

Item {
    id: root

    property string gameId
    property var game: GameLibrary.game(gameId)
    readonly property bool hasArt: (game.artwork ?? "") !== ""

    signal backRequested()

    Connections {
        target: GameLibrary
        function onGameUpdated(gameId) {
            if (gameId === root.gameId)
                root.game = GameLibrary.game(gameId)
        }
    }
    onGameIdChanged: game = GameLibrary.game(gameId)

    Flickable {
        anchors.fill: parent
        contentHeight: content.implicitHeight + Theme.pageMargin
        boundsBehavior: Flickable.StopAtBounds
        ScrollBar.vertical: ScrollBar {}

        ColumnLayout {
            id: content
            width: parent.width
            spacing: 0

            Item {
                Layout.fillWidth: true
                Layout.preferredHeight: 400
                clip: true

                Rectangle {
                    anchors.fill: parent
                    color: Theme.surface
                }
                Image {
                    anchors.fill: parent
                    source: root.hasArt ? Theme.art(root.game.artwork) : ""
                    sourceSize.width: 2200
                    fillMode: Image.PreserveAspectCrop
                }
                Rectangle {
                    anchors.fill: parent
                    gradient: Gradient {
                        GradientStop { position: 0.35; color: "#00101819" }
                        GradientStop { position: 1; color: Theme.background }
                    }
                }
                AppButton {
                    x: Theme.pageMargin
                    y: 24
                    iconName: "back"
                    text: "Library"
                    onClicked: root.backRequested()
                }
                Text {
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.bottom: parent.bottom
                    anchors.leftMargin: Theme.pageMargin
                    anchors.rightMargin: Theme.pageMargin
                    anchors.bottomMargin: 8
                    text: root.game.title ?? ""
                    color: Theme.text
                    font.family: Theme.displayFont
                    font.pixelSize: 64
                    font.weight: Font.DemiBold
                    elide: Text.ElideRight
                    textFormat: Text.PlainText
                }
            }

            RowLayout {
                Layout.fillWidth: true
                Layout.margins: Theme.pageMargin
                Layout.topMargin: 16
                spacing: 36

                PlayButton { game: root.game }
                InfoRow {
                    Layout.fillWidth: false
                    label: "Last played"
                    value: Theme.lastPlayed(root.game.daysSincePlayed ?? -1)
                }
                InfoRow {
                    Layout.fillWidth: false
                    label: "Play time"
                    value: root.game.minutesPlayed ? Theme.playTime(root.game.minutesPlayed) : "None"
                }
                ColumnLayout {
                    visible: (root.game.achievementsTotal ?? 0) > 0
                    Layout.fillWidth: false
                    Layout.preferredWidth: 180
                    spacing: 9

                    InfoRow {
                        label: "Achievements"
                        value: root.game.achievementsUnlocked + " of " + root.game.achievementsTotal
                    }
                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 4
                        color: Theme.line

                        Rectangle {
                            width: parent.width * (root.game.achievementsUnlocked ?? 0)
                                   / Math.max(1, root.game.achievementsTotal ?? 0)
                            height: parent.height
                            color: Theme.accent
                        }
                    }
                }
                Item { Layout.fillWidth: true }
            }

            RowLayout {
                Layout.fillWidth: true
                Layout.leftMargin: Theme.pageMargin
                Layout.rightMargin: Theme.pageMargin
                spacing: 48

                Text {
                    Layout.fillWidth: true
                    Layout.preferredWidth: 560
                    Layout.maximumWidth: 560
                    Layout.alignment: Qt.AlignTop
                    text: root.game.description || "No description yet."
                    color: root.game.description ? Theme.text : Theme.textMuted
                    font.pixelSize: 17
                    lineHeight: 1.4
                    wrapMode: Text.WordWrap
                }

                Rectangle {
                    Layout.preferredWidth: 340
                    Layout.preferredHeight: details.implicitHeight + 40
                    Layout.alignment: Qt.AlignTop
                    color: Theme.surface

                    ColumnLayout {
                        id: details
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.top: parent.top
                        anchors.margins: 20
                        spacing: 14

                        InfoRow {
                            label: "Comes from"
                            value: GameLibrary.sourceName(root.game.sourceId ?? "")
                        }
                        InfoRow {
                            label: "Runs with"
                            value: root.game.runner ?? ""
                        }
                        InfoRow {
                            label: "Starts"
                            value: root.game.command ?? ""
                        }
                    }
                }
                Item { Layout.fillWidth: true }
            }
        }
    }
}
