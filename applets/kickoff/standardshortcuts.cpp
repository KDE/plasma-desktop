/*
    SPDX-FileCopyrightText: 2026 Kristen McWilliam <kristen@kde.org>

    SPDX-License-Identifier: GPL-2.0-or-later
*/

#include "standardshortcuts.h"

#include <KStandardShortcut>

#include <QKeySequence>

StandardShortcuts::StandardShortcuts(QObject *parent)
    : QObject(parent)
{
}

bool StandardShortcuts::isOpenContextMenu(int key, int modifiers) const
{
    const int combined = (modifiers & ~Qt::KeypadModifier) | key;
    return KStandardShortcut::openContextMenu().contains(QKeySequence(combined));
}

#include "moc_standardshortcuts.cpp"
