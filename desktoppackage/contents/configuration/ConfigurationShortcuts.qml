/*
    SPDX-FileCopyrightText: 2013 Marco Martin <mart@kde.org>

    SPDX-License-Identifier: GPL-2.0-or-later
*/

import QtQuick
import org.kde.kquickcontrols
import org.kde.kirigami as Kirigami
import org.kde.plasma.plasmoid
import org.kde.kcmutils as KCM

KCM.SimpleKCM {
    id: root

    title: i18nc("@title:window for configuration page", "Shortcuts")

    property bool unsavedChanges: false

    function saveConfig() {
        Plasmoid.globalShortcut = button.keySequence
        unsavedChanges = false
    }

    Kirigami.Form {
        Kirigami.FormGroup {
            Kirigami.FormEntry {
                title: i18ndc("plasma_shell_org.kde.plasma.desktop", "@action:button set keyboard shortcut for", "Activate widget as if clicked:")
                contentItem: KeySequenceItem {
                    id: button
                    keySequence: Plasmoid.globalShortcut
                    patterns: ShortcutPattern.Modifier | ShortcutPattern.ModifierAndKey
                    onKeySequenceModified: root.unsavedChanges = keySequence !== Plasmoid.globalShortcut
                }
            }
        }
    }
}
