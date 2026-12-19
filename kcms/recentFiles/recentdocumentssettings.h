/*
 *   SPDX-FileCopyrightText: 2026 Peder Bergan <contact@pederbe.dev>
 *
 *   SPDX-License-Identifier: GPL-2.0-only OR GPL-3.0-only OR LicenseRef-KDE-Accepted-GPL
 */

#pragma once

#include <QObject>

namespace RecentFiles
{
namespace WhatToRemember
{
Q_NAMESPACE

enum class WhatToRemember {
    AllApplications = 0,
    NoApplications = 2,
};
Q_ENUM_NS(WhatToRemember)
}
std::optional<WhatToRemember::WhatToRemember> gloablDocumentRecordingSetting();
bool setRecentDocumentRecording(WhatToRemember::WhatToRemember whatToRemember);
}
