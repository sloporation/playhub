#pragma once

#include "core/Game.h"

#include <QList>
#include <QObject>

// The one interface every launcher integration implements (Steam, Custom, and
// later Epic, EA...). The library and the UI only ever talk to this, so adding
// a launcher means adding a class here and registering it in main.cpp.
class GameSource : public QObject
{
    Q_OBJECT

public:
    using QObject::QObject;

    virtual QString id() const = 0;   // stable key, e.g. "steam"
    virtual QString name() const = 0; // shown to the user, e.g. "Steam"
    virtual QList<Game> games() const = 0;

    virtual void launch(const QString &gameId) = 0;
    virtual void stop(const QString &gameId) = 0;
    virtual void install(const QString &gameId) = 0;

signals:
    void gameAdded(const Game &game);
    void gameChanged(const Game &game);
};
