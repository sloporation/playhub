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

public:
    explicit ShopCatalog(QObject *parent = nullptr);

    QVariantList shopfronts() const { return m_shopfronts; }

    // Adds an empty shopfront; the mockup does not fetch the URL.
    // Returns its index, or -1 if the URL is not a usable web address.
    Q_INVOKABLE int addShopfront(const QString &url);

signals:
    void shopfrontsChanged();

private:
    QVariantList m_shopfronts;
};
