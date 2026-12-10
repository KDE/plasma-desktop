/*
    SPDX-FileCopyrightText: 2026 Kristen McWilliam <kristen@kde.org>

    SPDX-License-Identifier: GPL-2.0-or-later
*/

#pragma once

#include <QObject>
#include <qqmlregistration.h>

/*!
 * Exposes the user-configurable KStandardShortcut actions to QML, since Qt's
 * StandardKey and Keys.onPressed handlers only cover a fixed set of keys.
 */
class StandardShortcuts : public QObject
{
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON

public:
    explicit StandardShortcuts(QObject *parent = nullptr);

    /*!
     * Whether the key combination matches any of the shortcuts configured
     * for KStandardShortcut::OpenContextMenu.
     */
    Q_INVOKABLE bool isOpenContextMenu(int key, int modifiers) const;
};
