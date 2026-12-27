#pragma once

#include <QObject>
#include <QVariantList>

// The shopfronts the user has added. A shopfront is only data (a name, a URL
// and a list of products), so a third party can run one without shipping code.
// The mockup reads two examples from a bundled JSON file.
class ShopCatalog : public QObject
{
    Q_OBJECT
    Q_PROPERTY(QVariantList shopfronts READ shopfronts NOTIFY shopfrontsChanged)
    Q_PROPERTY(QVariantList products READ products NOTIFY shopfrontsChanged)

public:
    explicit ShopCatalog(QObject *parent = nullptr);

    QVariantList shopfronts() const { return m_shopfronts; }

    // Everything on sale across all shopfronts. A game sold by several shops
    // appears once, at its lowest price, with "shops" naming every seller
    // (cheapest first). Assumes all prices share a currency.
    QVariantList products() const;

    // Adds an empty shopfront; the mockup does not fetch the URL.
    // Returns false if the URL is not a usable web address.
    Q_INVOKABLE bool addShopfront(const QString &url);
    Q_INVOKABLE void removeShopfront(int index);

signals:
    void shopfrontsChanged();

private:
    QVariantList m_shopfronts;
};
