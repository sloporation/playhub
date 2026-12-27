import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Playhub

ApplicationWindow {
    id: window

    readonly property var tabs: [
        { key: "store", name: "Store" },
        { key: "library", name: "Library" },
        { key: "settings", name: "Settings" }
    ]
    property string tab: "library"
    property string openGameId // a game's page, inside the library tab

    function showTab(key) {
        tab = key
        openGameId = ""
    }

    // Moves left or right through the tabs. A controller's LB and RB would
    // call this too.
    function stepTab(step) {
        const index = tabs.findIndex(entry => entry.key === tab)
        showTab(tabs[(index + step + tabs.length) % tabs.length].key)
    }

    function showGame(gameId) {
        tab = "library"
        openGameId = gameId
    }

    width: 1280
    height: 800
    minimumWidth: 960
    minimumHeight: 560
    visible: true
    title: "Playhub"
    color: Theme.background

    ColumnLayout {
        anchors.fill: parent
        spacing: 0

        TopBar {
            Layout.fillWidth: true
            tabs: window.tabs
            current: window.tab
            onTabRequested: key => window.showTab(key)
        }

        Item {
            Layout.fillWidth: true
            Layout.fillHeight: true

            StorePage {
                anchors.fill: parent
                visible: window.tab === "store"
                onMessage: text => toast.show(text)
                onAddShopRequested: addShopDialog.open()
            }

            LibraryPage {
                anchors.fill: parent
                visible: window.tab === "library" && window.openGameId === ""
                focus: visible
                onGameRequested: gameId => window.showGame(gameId)
                onAddGameRequested: addGameDialog.open()
                onAddLauncherRequested: addLauncherDialog.open()
            }

            GamePage {
                anchors.fill: parent
                visible: window.tab === "library" && window.openGameId !== ""
                gameId: window.openGameId
                onBackRequested: window.openGameId = ""
            }

            SettingsPage {
                anchors.fill: parent
                visible: window.tab === "settings"
                onAddLauncherRequested: addLauncherDialog.open()
                onAddShopRequested: addShopDialog.open()
            }

            Toast {
                id: toast
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.bottom: parent.bottom
                anchors.bottomMargin: 78
            }
        }
    }

    AddCustomGameDialog {
        id: addGameDialog
        onGameAdded: gameId => window.showGame(gameId)
    }

    AddLauncherDialog { id: addLauncherDialog }

    AddShopfrontDialog {
        id: addShopDialog
        onShopAdded: toast.show("Shopfront added. This mockup doesn't connect to it, so no games appear.")
    }

    Shortcut {
        sequences: ["Escape", StandardKey.Back]
        enabled: window.openGameId !== ""
        onActivated: window.openGameId = ""
    }
    Shortcut {
        sequences: ["Ctrl+Tab", "Ctrl+PgDown"]
        onActivated: window.stepTab(1)
    }
    Shortcut {
        sequences: ["Ctrl+Shift+Tab", "Ctrl+PgUp"]
        onActivated: window.stepTab(-1)
    }
}
