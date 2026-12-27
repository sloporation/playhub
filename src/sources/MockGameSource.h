#pragma once

#include "core/GameSource.h"

// Stands in for a real launcher integration while the UI is being designed.
// Games come from a bundled JSON file. Launching and installing are pretend:
// nothing is started or downloaded.
class MockGameSource : public GameSource
{
    Q_OBJECT

public:
    MockGameSource(const QString &id, const QString &name, const QString &jsonPath,
                   QObject *parent = nullptr);

    QString id() const override { return m_id; }
    QString name() const override { return m_name; }
    QList<Game> games() const override { return m_games; }

    void launch(const QString &gameId) override;
    void stop(const QString &gameId) override;
    void install(const QString &gameId) override;

protected:
    void add(const Game &game);

private:
    Game *find(const QString &gameId);

    QString m_id;
    QString m_name;
    QList<Game> m_games;
};
