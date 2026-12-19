/*
    SPDX-FileCopyrightText: 2012-2016 Ivan Cukic <ivan.cukic@kde.org>
    SPDX-FileCopyrightText: 2022 Méven Car <meven.car@kdenet.net>
    SPDX-FileCopyrightText: 2026 James Graham <james.h.graham@protonmail.com>

    SPDX-License-Identifier: GPL-2.0-only OR GPL-3.0-only OR LicenseRef-KDE-Accepted-GPL
*/

#pragma once

#include <KQuickManagedConfigModule>

#include "kactivitymanagerd_plugins_settings.h"

class KActivitiesData;

/**
 * RecentFilesKcm
 */
class RecentFilesKcm : public KQuickManagedConfigModule
{
    Q_OBJECT

    Q_PROPERTY(KActivityManagerdPluginsSettings *settings READ settings CONSTANT)

    Q_PROPERTY(bool showError READ showError NOTIFY showErrorChanged)

public:
    explicit RecentFilesKcm(QObject *parent, const KPluginMetaData &data);

    [[nodiscard]] KActivityManagerdPluginsSettings *settings() const;
    [[nodiscard]] bool showError() const;

    void load() override;
    void save() override;
    void defaults() override;

    Q_INVOKABLE void forget(int count, const QString &what);

Q_SIGNALS:
    void showErrorChanged();

private:
    KActivitiesData *m_data;
    bool m_showError = false;
};
