#include "shop/ShopCatalog.h"

#include <QFile>
#include <QJsonArray>
#include <QJsonDocument>
#include <QUrl>

ShopCatalog::ShopCatalog(QObject *parent) : QObject(parent)
{
    QFile file(QStringLiteral(":/qt/qml/Playhub/mock/shopfronts.json"));
    if (file.open(QIODevice::ReadOnly))
        m_shopfronts = QJsonDocument::fromJson(file.readAll()).array().toVariantList();
    else
        qWarning("Cannot read mock shopfronts");
}

int ShopCatalog::addShopfront(const QString &url)
{
    const auto parsed = QUrl::fromUserInput(url.trimmed());
    if (parsed.host().isEmpty() || !parsed.scheme().startsWith(u"http"))
        return -1;
    m_shopfronts.append(QVariantMap{{QStringLiteral("name"), parsed.host()},
                                    {QStringLiteral("url"), parsed.toString()},
                                    {QStringLiteral("products"), QVariantList()}});
    emit shopfrontsChanged();
    return int(m_shopfronts.size()) - 1;
}
