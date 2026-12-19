/*
    SPDX-FileCopyrightText: 2012-2016 Ivan Cukic <ivan.cukic@kde.org>
    SPDX-FileCopyrightText: 2022 Méven Car <meven.car@kdenet.net>
    SPDX-FileCopyrightText: 2026 James Graham <james.h.graham@protonmail.com>

    SPDX-License-Identifier: GPL-2.0-only OR GPL-3.0-only OR LicenseRef-KDE-Accepted-GPL
*/

#include "kcm_recentfiles.h"

#include <qqml.h>

#include "kactivitiesdata.h"
#include "recentdocumentssettings.h"
#include "resourcescoring_interface.h"

using namespace Qt::StringLiterals;

K_PLUGIN_FACTORY_WITH_JSON(KCMRecentFilesFactory, "kcm_recentFiles.json", registerPlugin<RecentFilesKcm>(); registerPlugin<KActivitiesData>();)

namespace
{
constexpr inline auto ActivityManagerDBusKey = "org.kde.ActivityManager"_L1;
constexpr inline auto ResourceScoringPathKey = "/ActivityManager/Resources/Scoring"_L1;
}

RecentFilesKcm::RecentFilesKcm(QObject *parent, const KPluginMetaData &data)
    : KQuickManagedConfigModule(parent, data)
    , m_data(new KActivitiesData(this))
{
    const auto uri = "org.kde.plasma.private.kcm_recentFiles";
    qmlRegisterUncreatableMetaObject(RecentFiles::WhatToRemember::staticMetaObject, uri, 1, 0, "WhatToRemember", {});
}

void RecentFilesKcm::load()
{
    if (m_showError) {
        m_showError = false;
        Q_EMIT showErrorChanged();
    }
    KQuickManagedConfigModule::load();
}

void RecentFilesKcm::save()
{
    const auto whatToRemember = static_cast<RecentFiles::WhatToRemember::WhatToRemember>(m_data->settings()->whatToRemember());
    const auto globalDocumentRecordingSetting = RecentFiles::gloablDocumentRecordingSetting();
    if (globalDocumentRecordingSetting != whatToRemember
        && !RecentFiles::setRecentDocumentRecording(static_cast<RecentFiles::WhatToRemember::WhatToRemember>(m_data->settings()->whatToRemember()))) {
        m_showError = true;
        Q_EMIT showErrorChanged();
        QTimer::singleShot(100, this, [this]() {
            setNeedsSave(true);
        });
        return;
    }
    KQuickManagedConfigModule::save();
}

void RecentFilesKcm::defaults()
{
    KQuickManagedConfigModule::defaults();
    if (m_showError) {
        m_showError = false;
        Q_EMIT showErrorChanged();
    }
}

KActivityManagerdPluginsSettings *RecentFilesKcm::settings() const
{
    return m_data->settings();
}

bool RecentFilesKcm::showError() const
{
    return m_showError;
}

void RecentFilesKcm::forget(int count, const QString &what)
{
    org::kde::ActivityManager::ResourcesScoring rankingsservice(ActivityManagerDBusKey, ResourceScoringPathKey, QDBusConnection::sessionBus());
    rankingsservice.DeleteRecentStats(QString(), count, what);
}

#include "kcm_recentfiles.moc"
