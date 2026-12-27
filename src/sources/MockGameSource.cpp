#include "sources/MockGameSource.h"

#include <QFile>
#include <QJsonArray>
#include <QJsonDocument>
#include <QTimer>

#include <algorithm>

MockGameSource::MockGameSource(const QString &id, const QString &name, const QString &jsonPath,
                               QObject *parent)
    : GameSource(parent), m_id(id), m_name(name)
{
    QFile file(jsonPath);
    if (!file.open(QIODevice::ReadOnly)) {
        qWarning("Cannot read mock games from %s", qPrintable(jsonPath));
        return;
    }
    const auto entries = QJsonDocument::fromJson(file.readAll()).array();
    for (const auto &entry : entries)
        m_games.append(Game::fromJson(entry.toObject(), m_id));
}

void MockGameSource::launch(const QString &gameId)
{
    auto *game = find(gameId);
    if (!game || game->state != Game::State::Ready)
        return;
    game->state = Game::State::Running;
    game->lastPlayed = QDateTime::currentDateTime();
    emit gameChanged(*game);
}

void MockGameSource::stop(const QString &gameId)
{
    auto *game = find(gameId);
    if (!game || game->state != Game::State::Running)
        return;
    game->state = Game::State::Ready;
    emit gameChanged(*game);
}

void MockGameSource::install(const QString &gameId)
{
    auto *game = find(gameId);
    if (!game || game->state != Game::State::NotInstalled)
        return;
    game->state = Game::State::Installing;
    game->installProgress = 0.0;
    emit gameChanged(*game);

    auto *timer = new QTimer(this);
    connect(timer, &QTimer::timeout, this, [this, timer, gameId] {
        auto *installing = find(gameId);
        installing->installProgress = std::min(1.0, installing->installProgress + 0.02);
        if (installing->installProgress >= 1.0) {
            installing->state = Game::State::Ready;
            timer->deleteLater();
        }
        emit gameChanged(*installing);
    });
    timer->start(100);
}

void MockGameSource::add(const Game &game)
{
    m_games.append(game);
    emit gameAdded(game);
}

Game *MockGameSource::find(const QString &gameId)
{
    const auto it = std::find_if(m_games.begin(), m_games.end(),
                                 [&](const Game &game) { return game.id == gameId; });
    return it == m_games.end() ? nullptr : &*it;
}
