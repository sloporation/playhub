import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Playhub
import Playhub.Backend

FocusScope {
    id: root

    signal gameRequested(string gameId)

    GridView {
        id: grid

        readonly property int gap: 20
        readonly property int columns: Math.max(2, Math.floor(width / 190))

        anchors.fill: parent
        anchors.leftMargin: Theme.pageMargin
        anchors.rightMargin: Theme.pageMargin - gap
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

            // The banner only shows on "All games", so the header changes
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
                    text: LibraryFilter.sourceId === "" ? "All games"
                                                        : GameLibrary.sourceName(LibraryFilter.sourceId)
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

                ComboBox {
                    id: sort
                    implicitHeight: 40
                    implicitWidth: 160
                    model: ["Recently played", "Title", "Most played"]
                    font.pixelSize: 15
                    onActivated: index => LibraryFilter.sortBy = index
                    background: Rectangle {
                        radius: Theme.radius
                        color: sort.hovered ? Theme.surfaceHover : Theme.surface
                        border.width: sort.visualFocus ? 2 : 1
                        border.color: sort.visualFocus ? Theme.accent : Theme.line
                    }
                    contentItem: Text {
                        leftPadding: 12
                        text: sort.displayText
                        color: Theme.text
                        font: sort.font
                        verticalAlignment: Text.AlignVCenter
                    }
                    indicator: Image {
                        x: sort.width - width - 10
                        anchors.verticalCenter: parent.verticalCenter
                        source: Theme.icon("back")
                        sourceSize: Qt.size(32, 32)
                        width: 16
                        height: 16
                        rotation: -90
                        opacity: 0.65
                    }
                    delegate: ItemDelegate {
                        id: option
                        required property string modelData
                        required property int index
                        width: sort.width
                        height: 38
                        highlighted: sort.highlightedIndex === index
                        background: Rectangle {
                            color: option.highlighted ? Theme.surfaceHover : Theme.surface
                        }
                        contentItem: Text {
                            leftPadding: 4
                            text: option.modelData
                            color: Theme.text
                            font.pixelSize: 15
                            verticalAlignment: Text.AlignVCenter
                        }
                    }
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
}
