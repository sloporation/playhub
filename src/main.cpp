#include "core/GameLibrary.h"
#include "core/LibraryFilter.h"
#include "shop/ShopCatalog.h"
#include "sources/CustomGameSource.h"
#include "sources/MockGameSource.h"

#include <QFont>
#include <QFontDatabase>
#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQuickStyle>

int main(int argc, char *argv[])
{
    QGuiApplication app(argc, argv);
    QGuiApplication::setApplicationName(QStringLiteral("Playhub"));
    QGuiApplication::setApplicationVersion(QStringLiteral("0.1.0"));
    QQuickStyle::setStyle(QStringLiteral("Basic"));

    const QString module = QStringLiteral(":/qt/qml/Playhub/");
    for (const auto *font : {"Barlow-Regular", "Barlow-Medium", "Barlow-SemiBold",
                             "BarlowCondensed-SemiBold"})
        QFontDatabase::addApplicationFont(module + QLatin1String("assets/fonts/") + QLatin1String(font) + QLatin1String(".ttf"));
    QGuiApplication::setFont(QFont(QStringLiteral("Barlow")));

    GameLibrary library;
    library.addSource(new MockGameSource(QStringLiteral("steam"), QStringLiteral("Steam"),
                                         module + QLatin1String("mock/steam.json")));
    auto *customGames = new CustomGameSource;
    library.addSource(customGames);

    LibraryFilter filter;
    filter.setSourceModel(&library);
    ShopCatalog shop;

    qmlRegisterSingletonInstance("Playhub.Backend", 1, 0, "GameLibrary", &library);
    qmlRegisterSingletonInstance("Playhub.Backend", 1, 0, "LibraryFilter", &filter);
    qmlRegisterSingletonInstance("Playhub.Backend", 1, 0, "CustomGames", customGames);
    qmlRegisterSingletonInstance("Playhub.Backend", 1, 0, "ShopCatalog", &shop);

    QQmlApplicationEngine engine;
    engine.addImportPath(QStringLiteral("qrc:/qt/qml"));
    QObject::connect(&engine, &QQmlApplicationEngine::objectCreated, &app,
                     [](const QObject *root) { if (!root) QCoreApplication::exit(1); },
                     Qt::QueuedConnection);
    engine.load(QUrl(QStringLiteral("qrc:/qt/qml/Playhub/qml/Main.qml")));
    return app.exec();
}
