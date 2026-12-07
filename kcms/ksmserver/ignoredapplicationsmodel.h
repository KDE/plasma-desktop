/*
    SPDX-FileCopyrightText: 2026 Christoph Wolk <cwo.kde@posteo.net>

    SPDX-License-Identifier: GPL-2.0-or-later
*/
#pragma once

#include <QAbstractListModel>
#include <qqmlintegration.h>

#include <KService>

class QQuickItem;

class IgnoredApplicationsModel : public QAbstractListModel
{
    Q_OBJECT

    Q_PROPERTY(QString ignoredApplications READ ignoredApplications WRITE setIgnoredApplications NOTIFY ignoredApplicationsChanged)

public:
    explicit IgnoredApplicationsModel(QObject *parent = nullptr);
    ~IgnoredApplicationsModel() override;

    int rowCount(const QModelIndex &parent = QModelIndex()) const override;
    QVariant data(const QModelIndex &index, int role = Qt::DisplayRole) const override;
    QString ignoredApplications() const;
    void setIgnoredApplications(const QString &ignoredApps);
    Q_INVOKABLE void addId(const QString &storageId);
    Q_INVOKABLE void remove(int row);
    Q_INVOKABLE void openAppDialog(QQuickItem *context);

Q_SIGNALS:

    void ignoredApplicationsChanged();

private:
    QStringList m_appIds;
    QList<KService::Ptr> m_serviceList;
};
