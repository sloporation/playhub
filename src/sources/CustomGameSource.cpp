#include "sources/CustomGameSource.h"

#include <QUuid>

CustomGameSource::CustomGameSource(QObject *parent)
    : MockGameSource(QStringLiteral("custom"), QStringLiteral("Custom"),
                     QStringLiteral(":/qt/qml/Playhub/mock/custom.json"), parent)
{
}

QString CustomGameSource::addGame(const QString &title, const QString &runner,
                                  const QString &command)
{
    Game game;
    game.id = id() + u':' + QUuid::createUuid().toString(QUuid::WithoutBraces);
    game.sourceId = id();
    game.title = title.trimmed();
    game.runner = runner;
    game.command = command.trimmed();
    game.state = Game::State::Ready;
    add(game);
    return game.id;
}
