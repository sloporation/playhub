import QtQuick
import QtQuick.Layouts
import Playhub

ColumnLayout {
    id: root

    property string label
    property string value

    spacing: 2

    Text {
        text: root.label
        color: Theme.textMuted
        font.pixelSize: 13
    }
    Text {
        Layout.fillWidth: true
        text: root.value
        color: Theme.text
        font.pixelSize: 16
        wrapMode: Text.WrapAnywhere
        textFormat: Text.PlainText
    }
}
