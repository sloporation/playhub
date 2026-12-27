import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Playhub
import Playhub.Backend

ApplicationWindow {
    id: window

    // Which screen is showing: "library", "game" or "shop".
    property string view: "library"
    property string openGameId
    property int openShop: 0

    function showLibrary(sourceId) {
        LibraryFilter.sourceId = sourceId
        view = "library"
    }

    function showGame(gameId) {
        openGameId = gameId
        view = "game"
    }

    function showShop(index) {
        openShop = index
        view = "shop"
    }

    width: 1280
    height: 800
    minimumWidth: 960
    minimumHeight: 560
    visible: true
    title: "Playhub"
    color: Theme.background

    RowLayout {
        anchors.fill: parent
        spacing: 0

        SideBar {
            Layout.fillHeight: true
            view: window.view
            openShop: window.openShop
            onLibraryRequested: sourceId => window.showLibrary(sourceId)
            onShopRequested: index => window.showShop(index)
            onAddGameRequested: addGameDialog.open()
            onAddShopRequested: addShopDialog.open()
        }

        Item {
            Layout.fillWidth: true
            Layout.fillHeight: true

            LibraryPage {
                anchors.fill: parent
                visible: window.view === "library"
                focus: visible
                onGameRequested: gameId => window.showGame(gameId)
            }

            GamePage {
                anchors.fill: parent
                visible: window.view === "game"
                gameId: window.openGameId
                onBackRequested: window.view = "library"
            }

            ShopPage {
                anchors.fill: parent
                visible: window.view === "shop"
                shop: ShopCatalog.shopfronts[window.openShop] ?? null
                onMessage: text => toast.show(text)
            }

            Toast {
                id: toast
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.bottom: parent.bottom
                anchors.bottomMargin: 28
            }
        }
    }

    AddCustomGameDialog {
        id: addGameDialog
        onGameAdded: gameId => window.showGame(gameId)
    }

    AddShopfrontDialog {
        id: addShopDialog
        onShopAdded: index => window.showShop(index)
    }

    Shortcut {
        sequences: ["Escape", StandardKey.Back]
        enabled: window.view === "game"
        onActivated: window.view = "library"
    }
}
