pragma Singleton
import QtQuick

QtObject {
    readonly property color background: "#101819"
    readonly property color bar: "#0B1112"
    readonly property color surface: "#1A2526"
    readonly property color surfaceHover: "#243233"
    readonly property color line: "#2B3A3B"
    readonly property color text: "#EAF0EC"
    readonly property color textMuted: "#9DB0AD"
    readonly property color accent: "#F5B83D"
    readonly property color accentHover: "#FFCB61"
    readonly property color accentText: "#1B1503"
    readonly property color error: "#FF9C86"

    readonly property string displayFont: "Barlow Condensed"
    readonly property int radius: 4
    readonly property int pageMargin: 32

    readonly property string assets: "qrc:/qt/qml/Playhub/assets/"
    function art(name: string): string { return assets + "art/" + name + ".svg" }
    function logo(name: string): string { return assets + "logos/" + name + ".svg" }
    function icon(name: string): string { return assets + "icons/" + name + ".svg" }

    function price(amount: real): string {
        return amount === 0 ? "Free" : "£" + amount.toFixed(2)
    }

    function playTime(minutes: int): string {
        if (minutes === 0)
            return "Not played yet"
        return minutes < 60 ? minutes + " min" : Math.round(minutes / 60) + " h"
    }

    function lastPlayed(days: int): string {
        if (days < 0)
            return "Never"
        if (days === 0)
            return "Today"
        if (days === 1)
            return "Yesterday"
        if (days < 30)
            return days + " days ago"
        const date = new Date()
        date.setDate(date.getDate() - days)
        return Qt.formatDate(date, "d MMM yyyy")
    }
}
