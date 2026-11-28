/*
    SPDX-FileCopyrightText: 2014 Aleix Pol Gonzalez <aleixpol@blue-systems.com>

    SPDX-License-Identifier: GPL-2.0-or-later
*/

import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Window

import org.kde.kirigami as Kirigami
import org.kde.kworkspace as KWorkspace
import org.kde.plasma.private.logoutgreeter

import "timer.js" as AutoTriggerTimer
import "controlsowner.js" as ControlsOwner

Item {
    id: root
    Kirigami.Theme.inherit: false
    Kirigami.Theme.colorSet: Kirigami.Theme.Complementary

    readonly property var sessionManagement: sessionManagementObject
    readonly property int shutdownType: sdtype
    readonly property int shutdownTypeDefault: -1
    readonly property int shutdownTypeNone: 0
    readonly property int shutdownTypeReboot: 1
    readonly property int shutdownTypeHalt: 2

    KWorkspace.SessionManagement {
        id: sessionManagementObject
    }

    function requestLogout() {
        sessionManagement.requestLogout(KWorkspace.SessionManagement.ConfirmationMode.Skip);
        Qt.quit();
    }

    function requestReboot(installUpdates) {
        if (installUpdates) {
            PackageKit.triggerReboot();
        } else if (PackageKit.softwareUpdatePending) {
            PackageKit.cancel();
        }
        sessionManagement.requestReboot(KWorkspace.SessionManagement.ConfirmationMode.Skip);
        Qt.quit();
    }

    function requestShutdown(installUpdates) {
        if (installUpdates) {
            PackageKit.triggerPowerOff();
        } else if (PackageKit.softwareUpdatePending) {
            PackageKit.cancel();
        }
        sessionManagement.requestShutdown(KWorkspace.SessionManagement.ConfirmationMode.Skip);
        Qt.quit();
    }

    property real timeout: 30
    property real remainingTime: root.timeout
    readonly property bool countingDown: countDownTimer.running

    property var currentAction: {
        switch (sdtype) {
        case root.shutdownTypeReboot:
            return () => requestReboot(PackageKit.softwareUpdatePending);
        case root.shutdownTypeHalt:
            return () => requestShutdown(PackageKit.softwareUpdatePending);
        default:
            return () => requestLogout();
        }
    }

    readonly property bool showAllOptions: shutdownType === shutdownTypeDefault

    Component {
        id: controlsComponent
        LogoutControls {}
    }

    function ensureControlsExist() {
        if (!ControlsOwner.controls) {
            ControlsOwner.controls = controlsComponent.createObject(root);
        }
    }

    Component.onCompleted: ensureControlsExist()

    // Not MouseArea: hovering a LogoutButton steals
    // the pointer from it, so containsMouse would flicker and the row would
    // flash in and out. HoverHandler is non-blocking, so it just tracks the
    // pointer position and stays accurate.
    HoverHandler {
        onHoveredChanged: {
            if (hovered) {
                if (root.Window.window) {
                    root.Window.window.requestActivate();
                }
                if (ControlsOwner.controls && ControlsOwner.controls.parent !== root) {
                    ControlsOwner.controls.parent = root;
                }
            }
        }
    }

    QQC2.Action {
        onTriggered: Qt.quit()
        shortcut: "Escape"
    }

    onRemainingTimeChanged: {
        if (remainingTime <= 0) {
            (currentAction)();
        }
    }

    Timer {
        id: countDownTimer
        running: !showAllOptions
        repeat: true
        interval: 1000
        onTriggered: remainingTime--
        Component.onCompleted: {
            AutoTriggerTimer.addCancelAutoTriggerCallback(function() {
                countDownTimer.running = false;
            });
        }
    }

    Rectangle {
        id: backgroundRect
        anchors.fill: parent
        // Intentionally hardcoded because any other color looks terrible here.
        // Any bug reports about illegible text or icons should be considered
        // a color scheme error and sent back to the user or their distro.
        color: "black"
        opacity: 0.85
    }
    MouseArea {
        anchors.fill: parent
        onClicked: Qt.quit()
    }
}
