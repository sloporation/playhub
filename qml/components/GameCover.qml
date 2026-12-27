import QtQuick
import QtQuick.Controls
import Playhub
import Playhub.Backend

// A game in the library grid: box art, title and one line of status.
Item {
    id: root

    required property var game
    property bool current: false

    readonly property bool installed: game.state === "ready" || game.state === "running"
    readonly property bool active: hover.hovered || current

    signal opened()

    HoverHandler {
        id: hover
        cursorShape: Qt.PointingHandCursor
    }
    TapHandler { onTapped: root.opened() }

    Accessible.role: Accessible.Button
    Accessible.name: game.title
    Accessible.onPressAction: opened()

    Rectangle {
        id: cover
        width: parent.width
        height: Math.round(width * 1.5)
        color: Theme.surface
        clip: true

        Image {
            anchors.fill: parent
            visible: root.game.artwork !== ""
            source: visible ? Theme.art(root.game.artwork) : ""
            sourceSize.height: 640
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
        }

        Image {
            width: parent.width
            y: root.game.titleAtBottom ? parent.height - height - 8 : 0
            visible: root.game.artwork !== ""
            source: visible ? Theme.logo(root.game.artwork) : ""
            sourceSize.width: 480
            fillMode: Image.PreserveAspectFit
            asynchronous: true
        }

        Text {
            anchors.fill: parent
            anchors.margins: 16
            visible: root.game.artwork === ""
            text: root.game.title
            color: Theme.text
            font.family: Theme.displayFont
            font.pixelSize: 30
            font.weight: Font.DemiBold
            wrapMode: Text.Wrap
            elide: Text.ElideRight
        }

        Rectangle {
            anchors.fill: parent
            visible: !root.installed
            color: Theme.background
            opacity: root.active ? 0.3 : 0.6
        }

        Rectangle {
            visible: root.game.state === "installing"
            anchors.bottom: parent.bottom
            width: parent.width * root.game.installProgress
            height: 5
            color: Theme.accent
        }

        Rectangle {
            anchors.fill: parent
            color: "transparent"
            border.width: root.active ? 3 : 0
            border.color: Theme.accent
        }

        AbstractButton {
            id: quickPlay

            visible: hover.hovered && root.game.state !== "installing"
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            anchors.margins: 12
            width: 48
            height: 48
            focusPolicy: Qt.NoFocus
            Accessible.name: ({ ready: "Play ", running: "Stop " }[root.game.state] ?? "Install ")
                             + root.game.title
            onClicked: {
                if (root.game.state === "ready")
                    GameLibrary.launch(root.game.gameId)
                else if (root.game.state === "running")
                    GameLibrary.stop(root.game.gameId)
                else
                    GameLibrary.install(root.game.gameId)
            }

            background: Rectangle {
                radius: width / 2
                color: quickPlay.hovered ? Theme.accentHover : Theme.accent
            }
            contentItem: Item {
                Image {
                    anchors.centerIn: parent
                    source: Theme.icon(({ ready: "play-dark", running: "stop-dark" })[root.game.state]
                                       ?? "download-dark")
                    sourceSize: Qt.size(48, 48)
                    width: 24
                    height: 24
                }
            }
        }
    }

    Text {
        id: title
        anchors.top: cover.bottom
        anchors.topMargin: 10
        width: parent.width
        text: root.game.title
        color: Theme.text
        font.pixelSize: 15
        font.weight: Font.DemiBold
        elide: Text.ElideRight
    }

    Text {
        anchors.top: title.bottom
        anchors.topMargin: 2
        width: parent.width
        text: {
            const source = GameLibrary.sourceName(root.game.sourceId)
            switch (root.game.state) {
            case "running": return "Running now"
            case "installing": return "Installing " + Math.round(root.game.installProgress * 100) + "%"
            case "notInstalled": return source + ", not installed"
            default: return source + ", " + Theme.playTime(root.game.minutesPlayed).toLowerCase()
            }
        }
        color: root.game.state === "running" ? Theme.accent : Theme.textMuted
        font.pixelSize: 13
        elide: Text.ElideRight
    }
}
