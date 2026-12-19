/*
 *   SPDX-FileCopyrightText: 2026 Peder Bergan <contact@pederbe.dev>
 *
 *   SPDX-License-Identifier: GPL-2.0-only OR GPL-3.0-only OR LicenseRef-KDE-Accepted-GPL
 */

#include <QCoreApplication>

#include "kactivitymanagerd_plugins_settings.h"
#include "recentdocumentssettings.h"

int main(int argc, char **argv)
{
    const QCoreApplication app(argc, argv);

    // The following order of preference is used:
    //  1 If the user has set whatToRemember, i.e. it is not default, the global setting is set to match whatToRemember.
    //  2 If the user has not set whatToRemember but has set the global setting, whatToRemember is set to match the global setting.
    //  3 If WhatToRemember is default and the global setting has not been set they are both made to match.

    auto config = KActivityManagerdPluginsSettings();
    const auto whatToRemember = static_cast<RecentFiles::WhatToRemember::WhatToRemember>(config.whatToRemember());
    const auto globalDocumentRecordingSetting = RecentFiles::gloablDocumentRecordingSetting();
    auto whatToRememberIsDefault = config.defaultWhatToRememberValue() == config.whatToRemember();
    if (!whatToRememberIsDefault && (!globalDocumentRecordingSetting || globalDocumentRecordingSetting != whatToRemember)
        && RecentFiles::setRecentDocumentRecording(whatToRemember)) {
        return EXIT_FAILURE;
    } else if (whatToRememberIsDefault && globalDocumentRecordingSetting) {
        config.setWhatToRemember(int(*globalDocumentRecordingSetting));
        config.save();
        return EXIT_SUCCESS;
    } else if (whatToRememberIsDefault && !globalDocumentRecordingSetting && RecentFiles::setRecentDocumentRecording(whatToRemember)) {
        return EXIT_FAILURE;
    }
    return EXIT_SUCCESS;
}
