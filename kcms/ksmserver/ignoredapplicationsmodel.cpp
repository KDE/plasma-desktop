/*
 *  SPDX-FileCopyrightText: 2026 Christoph Wolk <cwo.kde@posteo.net>
 *
 *  SPDX-License-Identifier: GPL-2.0-or-later
 */

#include <QAbstractListModel>
#include <QQuickItem>
#include <QQuickRenderControl>
#include <QRegularExpression>
#include <QWindow>

#include <KOpenWithDialog>
#include <iterator>

#include "ignoredapplicationsmodel.h"

IgnoredApplicationsModel::IgnoredApplicationsModel(QObject *parent)
    : QAbstractListModel(parent)
{
}

IgnoredApplicationsModel::~IgnoredApplicationsModel() = default;

int IgnoredApplicationsModel::rowCount(const QModelIndex &parent) const
{
    if (parent.isValid()) {
        return 0;
    }
    return m_serviceList.length();
}

QVariant IgnoredApplicationsModel::data(const QModelIndex &index, int role) const
{
    int row = index.row();
    if (row < 0 || row >= rowCount()) {
        return QVariant();
    }
    const auto service = m_serviceList.at(row);
    switch (role) {
    case Qt::DisplayRole:
        return service ? service->name() : m_appIds.at(row);
    case Qt::DecorationRole:
        return service ? service->icon() : QLatin1String("application-x-executable");
    }
    return QVariant();
}

void IgnoredApplicationsModel::addId(const QString &storageId)
{
    if (storageId.isEmpty() || m_appIds.contains(storageId)) {
        return;
    }
    beginInsertRows(QModelIndex(), rowCount(), rowCount());
    m_appIds.append(storageId);
    m_serviceList.append(KService::serviceByStorageId(storageId));
    endInsertRows();
    Q_EMIT ignoredApplicationsChanged();
}

void IgnoredApplicationsModel::remove(int row)
{
    if (row >= rowCount()) {
        return;
    }
    beginRemoveRows(QModelIndex(), row, row);
    m_appIds.remove(row);
    m_serviceList.remove(row);
    endRemoveRows();
    Q_EMIT ignoredApplicationsChanged();
}

QString IgnoredApplicationsModel::ignoredApplications() const
{
    return m_appIds.join(QLatin1String(","));
}

void IgnoredApplicationsModel::setIgnoredApplications(const QString &ignoredApps)
{
    if (ignoredApps == ignoredApplications()) {
        return;
    }
    beginResetModel();
    m_appIds.clear();
    m_serviceList.clear();
    if (!ignoredApps.isEmpty()) {
        m_appIds = ignoredApps.split(QRegularExpression("[,:]"), Qt::SkipEmptyParts);
        m_serviceList.reserve(m_appIds.count());
        std::transform(m_appIds.cbegin(), m_appIds.cend(), std::back_inserter(m_serviceList), [](const QString &appId) {
            return KService::serviceByMenuId(appId);
        });
    }
    endResetModel();
}

void IgnoredApplicationsModel::openAppDialog(QQuickItem *context)
{
    KOpenWithDialog *dialog = new KOpenWithDialog();
    if (context && context->window()) {
        dialog->winId(); // so it creates windowHandle
        dialog->windowHandle()->setTransientParent(QQuickRenderControl::renderWindowFor(context->window()));
        dialog->setWindowModality(Qt::WindowModal);
    }

    dialog->setAttribute(Qt::WA_DeleteOnClose);
    dialog->setSaveNewApplications(true);
    dialog->show();

    connect(dialog, &KOpenWithDialog::accepted, this, [this, dialog]() {
        if (!dialog->service()) {
            return;
        }
        addId(dialog->service()->storageId());
    });
}

#include "moc_ignoredapplicationsmodel.cpp"
