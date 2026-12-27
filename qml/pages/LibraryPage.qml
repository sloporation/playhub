import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Playhub
import Playhub.Backend

FocusScope {
    id: root

    signal gameRequested(string gameId)
    signal addGameRequested()
    signal addLauncherRequested()

    GridView {
        id: grid

        readonly property int gap: 20
        readonly property int columns: Math.max(2, Math.floor(width / 190))

        anchors.top: parent.top
        anchors.bottom: bottomBar.top
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.leftMargin: Theme.pageMargin
        anchors.rightMargin: Theme.pageMargin - gap
        clip: true
        focus: true
        keyNavigationEnabled: true
        boundsBehavior: Flickable.StopAtBounds
        cellWidth: Math.floor(width / columns)
        cellHeight: Math.round((cellWidth - gap) * 1.5) + 68
        model: LibraryFilter
        currentIndex: -1
        ScrollBar.vertical: ScrollBar {}

        Keys.onReturnPressed: if (currentItem) root.gameRequested(currentItem.game.gameId)

        header: ColumnLayout {
            width: grid.width - grid.gap
            spacing: 0

            // The banner only shows when nothing is filtered, so the header changes
            // height with the filter. Without this the banner reappears
            // above the visible area.
            onHeightChanged: Qt.callLater(grid.positionViewAtBeginning)

            Item {
                id: hero

                property var game: GameLibrary.game(GameLibrary.lastPlayedId)
                property bool shown: LibraryFilter.sourceId === "" && LibraryFilter.search === ""
                                     && game.gameId !== undefined

                visible: shown
                Layout.fillWidth: true
                Layout.topMargin: Theme.pageMargin
                Layout.preferredHeight: 300
                clip: true

                Connections {
                    target: GameLibrary
                    function onGameUpdated(gameId) {
                        if (gameId === GameLibrary.lastPlayedId)
                            hero.game = GameLibrary.game(gameId)
                    }
                    function onLastPlayedChanged() {
                        hero.game = GameLibrary.game(GameLibrary.lastPlayedId)
                    }
                }

                Rectangle {
                    anchors.fill: parent
                    color: Theme.surface
                }
                Image {
                    anchors.fill: parent
                    source: hero.game.artwork ? Theme.art(hero.game.artwork) : ""
                    sourceSize.width: 2000
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: true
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
                TapHandler { onTapped: root.gameRequested(hero.game.gameId) }

                ColumnLayout {
                    anchors.left: parent.left
                    anchors.bottom: parent.bottom
                    anchors.margins: 28
                    spacing: 4

                    Text {
                        text: hero.game.state === "running" ? "Running now" : "Pick up where you left off"
                        color: Theme.text
                        font.pixelSize: 15
                    }
                    Text {
                        text: hero.game.title ?? ""
                        color: Theme.text
                        font.family: Theme.displayFont
                        font.pixelSize: 52
                        font.weight: Font.DemiBold
                    }
                    Text {
                        Layout.bottomMargin: 14
                        text: hero.shown ? "Played " + Theme.lastPlayed(hero.game.daysSincePlayed).toLowerCase()
                                           + ", " + Theme.playTime(hero.game.minutesPlayed) + " in total" : ""
                        color: Theme.text
                        font.pixelSize: 15
                    }
                    PlayButton { game: hero.game }
                }
            }

            RowLayout {
                Layout.fillWidth: true
                Layout.topMargin: 28
                Layout.bottomMargin: 20
                spacing: 12

                Text {
                    Layout.fillWidth: true
                    text: "Games"
                    color: Theme.text
                    font.family: Theme.displayFont
                    font.pixelSize: 30
                    font.weight: Font.DemiBold
                    elide: Text.ElideRight
                }

                CheckBox {
                    id: installedOnly
                    text: "Installed only"
                    onToggled: LibraryFilter.installedOnly = checked
                    indicator: Rectangle {
                        y: (installedOnly.height - height) / 2
                        width: 20
                        height: 20
                        radius: 3
                        color: installedOnly.checked ? Theme.accent : Theme.surface
                        border.color: installedOnly.visualFocus ? Theme.text : Theme.line

                        Rectangle {
                            anchors.centerIn: parent
                            visible: installedOnly.checked
                            width: 10
                            height: 10
                            color: Theme.accentText
                        }
                    }
                    contentItem: Text {
                        leftPadding: 28
                        text: installedOnly.text
                        color: Theme.text
                        font.pixelSize: 15
                        verticalAlignment: Text.AlignVCenter
                    }
                }

                AppComboBox {
                    implicitWidth: 140
                    textRole: "name"
                    valueRole: "sourceId"
                    model: [{ sourceId: "", name: "All sources" }].concat(GameLibrary.sources)
                    onActivated: LibraryFilter.sourceId = currentValue
                }

                AppComboBox {
                    implicitWidth: 160
                    model: ["Recently played", "Title", "Most played"]
                    onActivated: index => LibraryFilter.sortBy = index
                }

                AppField {
                    Layout.preferredWidth: 200
                    iconName: "search"
                    placeholderText: "Search games"
                    onTextEdited: LibraryFilter.search = text
                }
            }
        }

        delegate: Item {
            id: cell

            required property var game
            required property int index

            width: grid.cellWidth
            height: grid.cellHeight

            GameCover {
                width: parent.width - grid.gap
                height: parent.height - 20
                game: cell.game
                current: grid.activeFocus && cell.GridView.isCurrentItem
                onOpened: root.gameRequested(cell.game.gameId)
            }
        }

        footer: Item {
            width: 1
            height: grid.count === 0 ? 120 : 12

            Text {
                visible: grid.count === 0
                text: LibraryFilter.search !== "" ? "No games match \"" + LibraryFilter.search + "\"."
                                                  : "No games here yet."
                color: Theme.textMuted
                font.pixelSize: 16
                textFormat: Text.PlainText
            }
        }
    }

    BottomBar {
        id: bottomBar
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom

        AppButton {
            quiet: true
            iconName: "plus"
            text: "Add a custom game"
            onClicked: root.addGameRequested()
        }
        AppButton {
            quiet: true
            iconName: "plus"
            text: "Add a launcher"
            onClicked: root.addLauncherRequested()
        }
    }
}
