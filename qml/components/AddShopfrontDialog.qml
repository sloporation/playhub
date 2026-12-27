import QtQuick
import QtQuick.Layouts
import Playhub
import Playhub.Backend

AppDialog {
    id: root

    signal shopAdded(int index)

    property bool invalid: false

    title: "Add a shopfront"
    actionText: "Add shopfront"
    canSubmit: urlField.text.trim() !== ""

    onOpened: {
        urlField.clear()
        invalid = false
        urlField.forceActiveFocus()
    }
    onSubmitted: {
        const index = ShopCatalog.addShopfront(urlField.text)
        invalid = index < 0
        if (invalid)
            return
        close()
        shopAdded(index)
    }

    contentItem: ColumnLayout {
        spacing: 8

        Text {
            Layout.fillWidth: true
            text: "Anyone can run a shopfront. Paste its web address and it appears in your sidebar."
            color: Theme.textMuted
            font.pixelSize: 15
            wrapMode: Text.WordWrap
        }
        AppField {
            id: urlField
            Layout.fillWidth: true
            Layout.topMargin: 8
            placeholderText: "https://"
            onTextEdited: root.invalid = false
            onAccepted: if (root.canSubmit) root.submitted()
        }
        Text {
            Layout.fillWidth: true
            Layout.bottomMargin: 12
            text: root.invalid ? "That isn't a web address. It should look like https://shop.example." : " "
            color: Theme.error
            font.pixelSize: 13
            wrapMode: Text.WordWrap
        }
    }
}
