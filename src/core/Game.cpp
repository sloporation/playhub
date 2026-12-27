#include "core/Game.h"

namespace {
QString stateName(Game::State state)
{
    switch (state) {
    case Game::State::NotInstalled: return QStringLiteral("notInstalled");
    case Game::State::Installing: return QStringLiteral("installing");
    case Game::State::Ready: return QStringLiteral("ready");
    case Game::State::Running: return QStringLiteral("running");
    }
    return {};
}
}

Game Game::fromJson(const QJsonObject &json, const QString &sourceId)
{
    Game game;
    game.id = sourceId + u':' + json[u"id"].toString();
    game.sourceId = sourceId;
    game.title = json[u"title"].toString();
    game.description = json[u"description"].toString();
    game.artwork = json[u"artwork"].toString();
    game.titleAtBottom = json[u"titleAtBottom"].toBool();
    game.runner = json[u"runner"].toString();
    game.command = json[u"command"].toString();
    game.state = json[u"installed"].toBool() ? State::Ready : State::NotInstalled;
    game.minutesPlayed = json[u"minutesPlayed"].toInt();
    if (json.contains(u"daysSincePlayed"))
        game.lastPlayed = QDateTime::currentDateTime().addDays(-json[u"daysSincePlayed"].toInt());
    const auto achievements = json[u"achievements"].toObject();
    game.achievementsUnlocked = achievements[u"unlocked"].toInt();
    game.achievementsTotal = achievements[u"total"].toInt();
    return game;
}

QVariantMap Game::toVariant() const
{
    return {
        {QStringLiteral("gameId"), id},
        {QStringLiteral("sourceId"), sourceId},
        {QStringLiteral("title"), title},
        {QStringLiteral("description"), description},
        {QStringLiteral("artwork"), artwork},
        {QStringLiteral("titleAtBottom"), titleAtBottom},
        {QStringLiteral("runner"), runner},
        {QStringLiteral("command"), command},
        {QStringLiteral("state"), stateName(state)},
        {QStringLiteral("installProgress"), installProgress},
        {QStringLiteral("minutesPlayed"), minutesPlayed},
        {QStringLiteral("daysSincePlayed"),
         lastPlayed.isValid() ? int(lastPlayed.daysTo(QDateTime::currentDateTime())) : -1},
        {QStringLiteral("achievementsUnlocked"), achievementsUnlocked},
        {QStringLiteral("achievementsTotal"), achievementsTotal},
    };
}
