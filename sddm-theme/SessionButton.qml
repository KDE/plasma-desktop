/*
    SPDX-FileCopyrightText: 2016 David Edmundson <davidedmundson@kde.org>
    SPDX-FileCopyrightText: 2022 Aleix Pol Gonzalez <aleixpol@kde.org>

    SPDX-License-Identifier: LGPL-2.0-or-later
*/

import QtQuick

import org.kde.plasma.components as PlasmaComponents

PlasmaComponents.ComboBox {
    id: root

    flat: true

    model: sessionModel
    textRole: "name"
    displayText: i18ndc("plasma-desktop-sddm-theme", "@action:button opens sessions menu %1 is current", "Desktop Session: %1", currentText)
    visible: count > 1

    Component.onCompleted: {
        currentIndex = sessionModel.lastIndex
    }

    signal sessionChanged()
    onActivated: sessionChanged()
}
