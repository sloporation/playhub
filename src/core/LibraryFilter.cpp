#include "core/LibraryFilter.h"

#include "core/GameLibrary.h"

LibraryFilter::LibraryFilter(QObject *parent) : QSortFilterProxyModel(parent)
{
    sort(0);
}

void LibraryFilter::setSourceId(const QString &sourceId)
{
    if (m_sourceId == sourceId)
        return;
    m_sourceId = sourceId;
    invalidateFilter();
    emit changed();
}

void LibraryFilter::setSearch(const QString &search)
{
    if (m_search == search)
        return;
    m_search = search;
    invalidateFilter();
    emit changed();
}

void LibraryFilter::setInstalledOnly(bool installedOnly)
{
    if (m_installedOnly == installedOnly)
        return;
    m_installedOnly = installedOnly;
    invalidateFilter();
    emit changed();
}

void LibraryFilter::setSortBy(SortBy sortBy)
{
    if (m_sortBy == sortBy)
        return;
    m_sortBy = sortBy;
    invalidate();
    emit changed();
}

bool LibraryFilter::filterAcceptsRow(int row, const QModelIndex &) const
{
    const auto &game = static_cast<const GameLibrary *>(sourceModel())->at(row);
    return (m_sourceId.isEmpty() || game.sourceId == m_sourceId)
        && (!m_installedOnly || game.isInstalled())
        && game.title.contains(m_search.trimmed(), Qt::CaseInsensitive);
}

bool LibraryFilter::lessThan(const QModelIndex &left, const QModelIndex &right) const
{
    const auto *library = static_cast<const GameLibrary *>(sourceModel());
    const auto &a = library->at(left.row());
    const auto &b = library->at(right.row());

    if (m_sortBy == RecentlyPlayed && a.lastPlayed != b.lastPlayed)
        return a.lastPlayed > b.lastPlayed; // never-played dates are invalid and sort last
    if (m_sortBy == MostPlayed && a.minutesPlayed != b.minutesPlayed)
        return a.minutesPlayed > b.minutesPlayed;
    return a.title.localeAwareCompare(b.title) < 0;
}
