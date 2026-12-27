#include "shop/ShopCatalog.h"

#include <QFile>
#include <QJsonArray>
#include <QJsonDocument>
#include <QHash>
#include <QUrl>

ShopCatalog::ShopCatalog(QObject *parent) : QObject(parent)
{
    QFile file(QStringLiteral(":/qt/qml/Playhub/mock/shopfronts.json"));
    if (file.open(QIODevice::ReadOnly))
        m_shopfronts = QJsonDocument::fromJson(file.readAll()).array().toVariantList();
    else
        qWarning("Cannot read mock shopfronts");
}

QVariantList ShopCatalog::products() const
{
    QVariantList merged;
    QHash<QString, int> indexByTitle;
    for (const auto &entry : m_shopfronts) {
        const auto shop = entry.toMap();
        const auto shopName = shop[QStringLiteral("name")].toString();
        const auto offers = shop[QStringLiteral("products")].toList();
        for (const auto &offer : offers) {
            auto product = offer.toMap();
            const auto key = product[QStringLiteral("title")].toString().toCaseFolded();
            const auto existing = indexByTitle.constFind(key);
            if (existing == indexByTitle.cend()) {
                product[QStringLiteral("shops")] = QStringList{shopName};
                indexByTitle.insert(key, int(merged.size()));
                merged.append(product);
                continue;
            }
            const auto best = merged.at(*existing).toMap();
            auto shops = best[QStringLiteral("shops")].toStringList();
            const bool cheaper = product[QStringLiteral("price")].toDouble()
                               < best[QStringLiteral("price")].toDouble();
            if (!cheaper)
                product = best;
            shops.insert(cheaper ? 0 : shops.size(), shopName);
            product[QStringLiteral("shops")] = shops;
            merged[*existing] = product;
        }
    }
    return merged;
}

bool ShopCatalog::addShopfront(const QString &url)
{
    const auto parsed = QUrl::fromUserInput(url.trimmed());
    if (parsed.host().isEmpty() || !parsed.scheme().startsWith(u"http"))
        return false;
    m_shopfronts.append(QVariantMap{{QStringLiteral("name"), parsed.host()},
                                    {QStringLiteral("url"), parsed.toString()},
                                    {QStringLiteral("products"), QVariantList()}});
    emit shopfrontsChanged();
    return true;
}

void ShopCatalog::removeShopfront(int index)
{
    if (index < 0 || index >= m_shopfronts.size())
        return;
    m_shopfronts.removeAt(index);
    emit shopfrontsChanged();
}
