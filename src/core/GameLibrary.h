#pragma once

#include "core/GameSource.h"

#include <QAbstractListModel>
#include <QVariantList>

// Every game from every configured source, merged into one list.
class GameLibrary : public QAbstractListModel
{
    Q_OBJECT
    Q_PROPERTY(QVariantList sources READ sources NOTIFY sourcesChanged)
    Q_PROPERTY(int count READ count NOTIFY sourcesChanged)
    Q_PROPERTY(QString lastPlayedId READ lastPlayedId NOTIFY lastPlayedChanged)

public:
    enum Role { GameRole = Qt::UserRole + 1 };

    explicit GameLibrary(QObject *parent = nullptr);

    // Takes ownership of the source.
    void addSource(GameSource *source);

    int rowCount(const QModelIndex &parent = {}) const override;
    QVariant data(const QModelIndex &index, int role) const override;
    QHash<int, QByteArray> roleNames() const override;

    const Game &at(int row) const { return m_games.at(row); }
    int count() const { return int(m_games.size()); }
    QVariantList sources() const;
    QString lastPlayedId() const;

    Q_INVOKABLE QVariantMap game(const QString &gameId) const;
    Q_INVOKABLE QString sourceName(const QString &sourceId) const;
    Q_INVOKABLE bool ownsTitle(const QString &title) const;
    Q_INVOKABLE void launch(const QString &gameId);
    Q_INVOKABLE void stop(const QString &gameId);
    Q_INVOKABLE void install(const QString &gameId);

signals:
    void sourcesChanged();
    void lastPlayedChanged();
    void gameUpdated(const QString &gameId);

private:
    int rowOf(const QString &gameId) const;
    GameSource *sourceFor(const QString &gameId) const;
    void onGameAdded(const Game &game);
    void onGameChanged(const Game &game);

    QList<GameSource *> m_sources;
    QList<Game> m_games;
};
