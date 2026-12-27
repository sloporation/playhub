import QtQuick
import Playhub
import Playhub.Backend

// The one button that matters. It plays, stops or installs, depending on what
// state the game is in.
AppButton {
    id: root

    required property var game
    readonly property string gameState: game.state ?? "ready"

    implicitHeight: 52
    implicitWidth: 184
    font.pixelSize: 19
    primary: gameState === "ready" || gameState === "notInstalled"
    enabled: gameState !== "installing"
    opacity: 1
    iconName: ({ ready: "play", running: "stop", notInstalled: "download" })[gameState] ?? ""
    text: ({
        ready: "Play",
        running: "Stop",
        notInstalled: "Install",
        installing: "Installing " + Math.round((game.installProgress ?? 0) * 100) + "%"
    })[gameState]

    onClicked: {
        if (gameState === "ready")
            GameLibrary.launch(game.gameId)
        else if (gameState === "running")
            GameLibrary.stop(game.gameId)
        else if (gameState === "notInstalled")
            GameLibrary.install(game.gameId)
    }

    Rectangle {
        visible: root.gameState === "installing"
        anchors.left: parent.left
        anchors.bottom: parent.bottom
        width: parent.width * (root.game.installProgress ?? 0)
        height: 4
        color: Theme.accent
    }
}
