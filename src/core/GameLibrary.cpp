#include "core/GameLibrary.h"

#include <algorithm>

GameLibrary::GameLibrary(QObject *parent) : QAbstractListModel(parent) {}

void GameLibrary::addSource(GameSource *source)
{
    source->setParent(this);
    m_sources.append(source);
    connect(source, &GameSource::gameAdded, this, &GameLibrary::onGameAdded);
    connect(source, &GameSource::gameChanged, this, &GameLibrary::onGameChanged);

    const auto games = source->games();
    if (!games.isEmpty()) {
        beginInsertRows({}, count(), count() + int(games.size()) - 1);
        m_games.append(games);
        endInsertRows();
    }
    emit sourcesChanged();
    emit lastPlayedChanged();
}

int GameLibrary::rowCount(const QModelIndex &parent) const
{
    return parent.isValid() ? 0 : count();
}

QVariant GameLibrary::data(const QModelIndex &index, int role) const
{
    if (!checkIndex(index, CheckIndexOption::IndexIsValid) || role != GameRole)
        return {};
    return m_games.at(index.row()).toVariant();
}

QHash<int, QByteArray> GameLibrary::roleNames() const
{
    return {{GameRole, "game"}};
}

QVariantList GameLibrary::sources() const
{
    QVariantList list;
    for (const auto *source : m_sources) {
        const auto owned = std::count_if(m_games.cbegin(), m_games.cend(),
            [&](const Game &game) { return game.sourceId == source->id(); });
        list.append(QVariantMap{{QStringLiteral("sourceId"), source->id()},
                                {QStringLiteral("name"), source->name()},
                                {QStringLiteral("count"), int(owned)}});
    }
    return list;
}

QString GameLibrary::lastPlayedId() const
{
    const Game *latest = nullptr;
    for (const auto &game : m_games) {
        if (game.isInstalled() && game.lastPlayed.isValid()
            && (!latest || game.lastPlayed > latest->lastPlayed))
            latest = &game;
    }
    return latest ? latest->id : QString();
}

QVariantMap GameLibrary::game(const QString &gameId) const
{
    const int row = rowOf(gameId);
    return row < 0 ? QVariantMap() : m_games.at(row).toVariant();
}

QString GameLibrary::sourceName(const QString &sourceId) const
{
    for (const auto *source : m_sources) {
        if (source->id() == sourceId)
            return source->name();
    }
    return {};
}

bool GameLibrary::ownsTitle(const QString &title) const
{
    return std::any_of(m_games.cbegin(), m_games.cend(), [&](const Game &game) {
        return game.title.compare(title, Qt::CaseInsensitive) == 0;
    });
}

void GameLibrary::launch(const QString &gameId)
{
    if (auto *source = sourceFor(gameId))
        source->launch(gameId);
}

void GameLibrary::stop(const QString &gameId)
{
    if (auto *source = sourceFor(gameId))
        source->stop(gameId);
}

void GameLibrary::install(const QString &gameId)
{
    if (auto *source = sourceFor(gameId))
        source->install(gameId);
}

int GameLibrary::rowOf(const QString &gameId) const
{
    for (int row = 0; row < count(); ++row) {
        if (m_games.at(row).id == gameId)
            return row;
    }
    return -1;
}

GameSource *GameLibrary::sourceFor(const QString &gameId) const
{
    const int row = rowOf(gameId);
    if (row < 0)
        return nullptr;
    for (auto *source : m_sources) {
        if (source->id() == m_games.at(row).sourceId)
            return source;
    }
    return nullptr;
}

void GameLibrary::onGameAdded(const Game &game)
{
    beginInsertRows({}, count(), count());
    m_games.append(game);
    endInsertRows();
    emit sourcesChanged();
}

void GameLibrary::onGameChanged(const Game &game)
{
    const int row = rowOf(game.id);
    if (row < 0)
        return;
    const QString previousLastPlayed = lastPlayedId();
    m_games[row] = game;
    emit dataChanged(index(row), index(row));
    emit gameUpdated(game.id);
    if (lastPlayedId() != previousLastPlayed)
        emit lastPlayedChanged();
}
