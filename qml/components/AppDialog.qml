import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Playhub

// Shared frame for dialogs: a title, the form, then Cancel and one action.
// Leave actionText empty for a dialog that only closes.
Dialog {
    id: root

    property string actionText: "Add"
    property bool canSubmit: true
    property string cancelText: "Cancel"

    signal submitted()

    parent: Overlay.overlay
    anchors.centerIn: parent
    width: Math.min(460, parent.width - 48)
    modal: true
    padding: 24
    topPadding: 8

    background: Rectangle {
        color: Theme.background
        radius: Theme.radius
        border.color: Theme.line
    }
    Overlay.modal: Rectangle { color: "#B3060A0A" }

    header: Text {
        text: root.title
        padding: 24
        bottomPadding: 8
        color: Theme.text
        font.family: Theme.displayFont
        font.pixelSize: 28
        font.weight: Font.DemiBold
    }

    footer: RowLayout {
        spacing: 10

        Item { Layout.fillWidth: true }
        AppButton {
            Layout.bottomMargin: 24
            Layout.rightMargin: root.actionText === "" ? 24 : 0
            text: root.cancelText
            onClicked: root.close()
        }
        AppButton {
            visible: root.actionText !== ""
            Layout.rightMargin: 24
            Layout.bottomMargin: 24
            text: root.actionText
            primary: true
            enabled: root.canSubmit
            onClicked: root.submitted()
        }
    }
}
