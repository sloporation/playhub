#pragma once

#include <QDateTime>
#include <QJsonObject>
#include <QString>
#include <QVariantMap>

// One entry in the library, whichever launcher it came from.
struct Game {
    enum class State { NotInstalled, Installing, Ready, Running };

    QString id;       // unique across the library, e.g. "steam:hollow-tide"
    QString sourceId; // which GameSource owns it
    QString title;
    QString description;
    QString artwork;         // asset name; empty means "draw a plain cover"
    bool titleAtBottom = false; // where the title sits on the cover art
    QString runner;          // e.g. "Proton 9.0", "Wine 9.0", "Bash script"
    QString command;         // what the runner starts
    State state = State::NotInstalled;
    double installProgress = 0.0;
    int minutesPlayed = 0;
    QDateTime lastPlayed;
    int achievementsUnlocked = 0;
    int achievementsTotal = 0;

    bool isInstalled() const { return state == State::Ready || state == State::Running; }

    static Game fromJson(const QJsonObject &json, const QString &sourceId);
    QVariantMap toVariant() const;
};
