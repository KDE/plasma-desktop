/*
    SPDX-FileCopyrightText: 2017 Marco Martin <mart@kde.org>
    SPDX-FileCopyrightText: 2022 Nate Graham <nate@kde.org>

    SPDX-License-Identifier: LGPL-2.0-only
*/

pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts

import org.kde.kirigami as Kirigami
import org.kde.plasma.core as PlasmaCore

Kirigami.FormAction {
    id: button

    required property string kcmPlugin

    readonly property PlasmaCore.Action kcmAction: kcm.kcmAction(kcmPlugin)

    action: Kirigami.Action {
        fromQAction: kcmAction

        onTriggered: {
            if (button.kcmAction) {
                button.kcmAction.trigger();
            }
        }
    }

}

