/*
 *   SPDX-FileCopyrightText: 2026 Peder Bergan <contact@pederbe.dev>
 *
 *   SPDX-License-Identifier: GPL-2.0-only OR GPL-3.0-only OR LicenseRef-KDE-Accepted-GPL
 */

#include "recentdocumentssettings.h"

#include <KConfig>
#include <KConfigGroup>
#include <KRecentDocument>

using namespace Qt::StringLiterals;

namespace
{
constexpr auto globalConfigName = "kdeglobals"_L1;
constexpr auto globalGroupName = "RecentDocuments"_L1;
}

namespace RecentFiles
{
std::optional<WhatToRemember::WhatToRemember> gloablDocumentRecordingSetting()
{
    KConfig config(globalConfigName, KConfig::SimpleConfig);
    const auto group = config.group(globalGroupName);
    if (!group.hasKey("UseRecent")) {
        return std::nullopt;
    }
    return group.readEntry("UseRecent", true) ? WhatToRemember::WhatToRemember::AllApplications : WhatToRemember::WhatToRemember::NoApplications;
}

bool setRecentDocumentRecording(WhatToRemember::WhatToRemember whatToRemember)
{
    const auto enabled = whatToRemember == WhatToRemember::WhatToRemember::AllApplications;
    const KConfig effectiveConfig(globalConfigName, KConfig::NoGlobals);
    const auto effectiveGroup = effectiveConfig.group(globalGroupName);
    if (effectiveGroup.isEntryImmutable("UseRecent")) {
        if (effectiveGroup.readEntry("UseRecent", true) != enabled) {
            return false;
        }
    } else {
        // Persist an explicit choice even when it matches a mutable system default.
        KConfig config(globalConfigName, KConfig::SimpleConfig);
        config.group(globalGroupName).writeEntry("UseRecent", enabled, KConfig::Notify);
        if (config.isDirty() && !config.syncNow()) {
            config.markAsClean();
            return false;
        }
    }
    if (!enabled) {
        KRecentDocument::clear();
    }
    return true;
}
}
