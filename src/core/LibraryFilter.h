#pragma once

#include <QSortFilterProxyModel>

// The library as the user currently has it filtered, searched and sorted.
class LibraryFilter : public QSortFilterProxyModel
{
    Q_OBJECT
    Q_PROPERTY(QString sourceId MEMBER m_sourceId WRITE setSourceId NOTIFY changed)
    Q_PROPERTY(QString search MEMBER m_search WRITE setSearch NOTIFY changed)
    Q_PROPERTY(bool installedOnly MEMBER m_installedOnly WRITE setInstalledOnly NOTIFY changed)
    Q_PROPERTY(SortBy sortBy MEMBER m_sortBy WRITE setSortBy NOTIFY changed)

public:
    enum SortBy { RecentlyPlayed, Title, MostPlayed };
    Q_ENUM(SortBy)

    explicit LibraryFilter(QObject *parent = nullptr);

    void setSourceId(const QString &sourceId);
    void setSearch(const QString &search);
    void setInstalledOnly(bool installedOnly);
    void setSortBy(SortBy sortBy);

signals:
    void changed();

protected:
    bool filterAcceptsRow(int row, const QModelIndex &parent) const override;
    bool lessThan(const QModelIndex &left, const QModelIndex &right) const override;

private:
    QString m_sourceId; // empty means every source
    QString m_search;
    bool m_installedOnly = false;
    SortBy m_sortBy = RecentlyPlayed;
};
