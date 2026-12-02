/*
    SPDX-FileCopyrightText: 2014 Aleix Pol Gonzalez <aleixpol@blue-systems.com>

    SPDX-License-Identifier: GPL-2.0-or-later
*/

import QtQuick
import QtQuick.Layouts

import org.kde.plasma.components as PlasmaComponents
import org.kde.coreaddons as KCoreAddons
import org.kde.kirigami as Kirigami
import org.kde.kirigami.delegates as KirigamiDelegates
import org.kde.plasma.private.logoutgreeter

import org.kde.breeze.components

import org.kde.plasma.private.sessions

Item {
    id: controls
    Kirigami.Theme.inherit: false
    Kirigami.Theme.colorSet: Kirigami.Theme.Complementary
    anchors.fill: parent

    readonly property Item hostRoot: parent
    readonly property bool showAllOptions: hostRoot.shutdownType === hostRoot.shutdownTypeDefault

    opacity: 0
    onHostRootChanged: fadeIn.restart()

    NumberAnimation {
        id: fadeIn
        target: controls
        property: "opacity"
        from: 0
        to: 1
        duration: Kirigami.Units.longDuration
        easing.type: Easing.InOutQuad
    }

    KCoreAddons.KUser {
        id: kuser
    }

    // For showing an "other users are logged in" hint
    SessionsModel {
        id: otherSessionsModel

        // In case the default values ever change
        includeUnusedSessions: false
        includeOwnSession: false
    }

    Item {
        width: Kirigami.Units.gridUnit * 8
        height: Kirigami.Units.gridUnit * 9
        anchors {
            horizontalCenter: parent.horizontalCenter
            bottom: parent.verticalCenter
        }

        UserDelegate {
            anchors.fill: parent
            constrainText: false
            avatarPath: kuser.faceIconUrl
            iconSource: "user-identity"
            isCurrent: true
            name: kuser.fullName
        }
    }
    ColumnLayout {
        id: column

        anchors {
            top: parent.verticalCenter
            topMargin: Kirigami.Units.gridUnit * 2
            horizontalCenter: parent.horizontalCenter
        }
        spacing: Kirigami.Units.largeSpacing

        height: Math.max(implicitHeight, Kirigami.Units.gridUnit * 10)
        width: Math.max(implicitWidth, Kirigami.Units.gridUnit * 16)

        PlasmaComponents.Label {
            font.pointSize: Kirigami.Theme.defaultFont.pointSize + 1
            Layout.alignment: Qt.AlignHCenter
            //opacity, as visible would re-layout
            opacity: controls.hostRoot.countingDown ? 1 : 0
            Behavior on opacity {
                PropertyAnimation {
                    duration: Kirigami.Units.longDuration
                    easing.type: Easing.InOutQuad
                }
            }
            text: {
                switch (controls.hostRoot.shutdownType) {
                    case controls.hostRoot.shutdownTypeReboot:
                        return PackageKit.softwareUpdatePending ? i18ndp("plasma_shell_org.kde.plasma.desktop", "Installing software updates and restarting in 1 second", "Installing software updates and restarting in %1 seconds", controls.hostRoot.remainingTime)
                        : i18ndp("plasma_shell_org.kde.plasma.desktop", "Restarting in 1 second", "Restarting in %1 seconds", controls.hostRoot.remainingTime);
                    case controls.hostRoot.shutdownTypeNone:
                        return i18ndp("plasma_shell_org.kde.plasma.desktop", "Logging out in 1 second", "Logging out in %1 seconds", controls.hostRoot.remainingTime);
                    case controls.hostRoot.shutdownTypeHalt:
                    default:
                        return PackageKit.softwareUpdatePending ? i18ndp("plasma_shell_org.kde.plasma.desktop", "Installing software updates and shutting down in 1 second", "Installing software updates and shutting down in %1 seconds", controls.hostRoot.remainingTime)
                        : i18ndp("plasma_shell_org.kde.plasma.desktop", "Shutting down in 1 second", "Shutting down in %1 seconds", controls.hostRoot.remainingTime);
                }
            }
            textFormat: Text.PlainText
        }

        PlasmaComponents.Label {
            font.pointSize: Kirigami.Theme.defaultFont.pointSize + 1
            Layout.maximumWidth: Math.max(Kirigami.Units.gridUnit * 16, logoutButtonsRow.implicitWidth)
            Layout.alignment: Qt.AlignHCenter
            Layout.fillWidth: true
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.WordWrap
            font.italic: true
            text: i18ndp("plasma_shell_org.kde.plasma.desktop",
                         "One other user is currently logged in. If the computer is shut down or restarted, that user may lose work.",
                         "%1 other users are currently logged in. If the computer is shut down or restarted, those users may lose work.",
                         otherSessionsModel.count)
            textFormat: Text.PlainText
            visible: otherSessionsModel.count > 0 && (controls.hostRoot.shutdownType !== controls.hostRoot.shutdownTypeNone || controls.showAllOptions)
        }

        PlasmaComponents.Label {
            font.pointSize: Kirigami.Theme.defaultFont.pointSize + 1
            Layout.maximumWidth: Math.max(Kirigami.Units.gridUnit * 16, logoutButtonsRow.implicitWidth)
            Layout.alignment: Qt.AlignHCenter
            Layout.fillWidth: true
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.WordWrap
            font.italic: true
            text: {
                if (Logind.isUefi) {
                    return i18nd("plasma_shell_org.kde.plasma.desktop", "When restarted, the computer will enter UEFI firmware settings.");
                } else {
                    return i18nd("plasma_shell_org.kde.plasma.desktop", "When restarted, the computer will enter the firmware setup screen.");
                }
            }
            textFormat: Text.PlainText
            visible: Logind.rebootToFirmwareSetup
        }

        PlasmaComponents.Label {
            font.pointSize: Kirigami.Theme.defaultFont.pointSize + 1
            Layout.maximumWidth: Math.max(Kirigami.Units.gridUnit * 16, logoutButtonsRow.implicitWidth)
            Layout.alignment: Qt.AlignHCenter
            Layout.fillWidth: true
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.WordWrap
            font.italic: true
            text: i18nd("plasma_shell_org.kde.plasma.desktop", "When restarted, the computer will enter the boot loader menu.")
            textFormat: Text.PlainText
            visible: Logind.rebootToBootLoaderMenu
        }

        PlasmaComponents.Label {
            font.pointSize: Kirigami.Theme.defaultFont.pointSize + 1
            Layout.maximumWidth: Math.max(Kirigami.Units.gridUnit * 16, logoutButtonsRow.implicitWidth)
            Layout.alignment: Qt.AlignHCenter
            Layout.fillWidth: true
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.WordWrap
            font.italic: true
            text: i18ndc("plasma_shell_org.kde.plasma.desktop", "%1 is a boot loader entry", "When restarted, the computer will switch to %1.", Logind.rebootToBootLoaderEntry)
            textFormat: Text.PlainText
            visible: Logind.rebootToBootLoaderEntry !== ""
        }

        PlasmaComponents.Label {
            font.pointSize: Kirigami.Theme.defaultFont.pointSize + 1
            Layout.maximumWidth: Math.max(Kirigami.Units.gridUnit * 16, logoutButtonsRow.implicitWidth)
            Layout.alignment: Qt.AlignHCenter
            Layout.fillWidth: true
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.WordWrap
            font.italic: true
            text: i18nd("plasma_shell_org.kde.plasma.desktop", "The following apps are busy or have unsaved changes.");
            visible: logoutPromptRepeater.count > 0
        }

        Repeater {
            id: logoutPromptRepeater
            model: LogoutInhibitionsModel
            delegate: KirigamiDelegates.IconTitleSubtitle {
                required property string appName
                required property string appIcon
                required property string reason
                icon.name: appIcon
                title: appName
                subtitle: reason
            }
        }

        GridLayout {
            id: logoutButtonsRow

            readonly property int spacing: Kirigami.Units.largeSpacing
            rowSpacing: spacing
            columnSpacing: spacing

            Layout.topMargin: Kirigami.Units.gridUnit * 2 - column.spacing
            Layout.alignment: Qt.AlignHCenter

            readonly property int buttonCount: visibleChildren.length
            readonly property int singleRowWidth: (children[0].implicitWidth * buttonCount) + (spacing * (buttonCount - 1))
            columns: singleRowWidth < controls.width ? buttonCount : Math.ceil(buttonCount / 2)

            LogoutButton {
                id: suspendButton
                objectName: "suspendButton"
                icon.name: "system-suspend"
                text: controls.showAllOptions ? i18ndc("plasma_shell_org.kde.plasma.desktop", "Suspend to RAM", "Slee&p")
                                          : i18ndc("plasma_shell_org.kde.plasma.desktop", "Suspend to RAM", "Slee&p Now")
                onClicked: {
                    controls.hostRoot.sessionManagement.suspend();
                    Qt.quit();
                }
                KeyNavigation.left: cancelButton
                KeyNavigation.right: hibernateButton
                visible: controls.hostRoot.sessionManagement.canSuspend && controls.showAllOptions
            }
            LogoutButton {
                id: hibernateButton
                objectName: "hibernateButton"
                icon.name: "system-suspend-hibernate"
                text: controls.showAllOptions ? i18nd("plasma_shell_org.kde.plasma.desktop", "&Hibernate")
                                          : i18nd("plasma_shell_org.kde.plasma.desktop", "&Hibernate Now")
                onClicked: {
                    controls.hostRoot.sessionManagement.hibernate();
                    Qt.quit();
                }
                KeyNavigation.left: suspendButton
                KeyNavigation.right: rebootButton
                visible: controls.hostRoot.sessionManagement.canHibernate && controls.showAllOptions
            }
            LogoutButton {
                id: rebootButton
                objectName: "rebootButton"
                icon.name: PackageKit.softwareUpdatePending ? "system-reboot-update" : "system-reboot"
                text: {
                    if (PackageKit.softwareUpdatePending) {
                        return i18ndc("plasma_shell_org.kde.plasma.desktop", "@action:button Keep short", "Install Updates and Restart")
                    } else {
                        return controls.showAllOptions ? i18nd("plasma_shell_org.kde.plasma.desktop", "&Restart")
                                                   : i18nd("plasma_shell_org.kde.plasma.desktop", "&Restart Now")
                    }
                }
                onClicked: {
                    controls.hostRoot.requestReboot(PackageKit.softwareUpdatePending);
                }
                KeyNavigation.left: hibernateButton
                KeyNavigation.right: rebootWithoutUpdatesButton
                focus: controls.hostRoot.shutdownType === controls.hostRoot.shutdownTypeReboot
                visible: controls.hostRoot.sessionManagement.canShutdown && (controls.hostRoot.shutdownType === controls.hostRoot.shutdownTypeReboot || controls.showAllOptions)
            }
            LogoutButton {
                id: rebootWithoutUpdatesButton
                objectName: "rebootWithoutUpdatesButton"
                icon.name: "system-reboot"
                text: controls.showAllOptions ? i18nd("plasma_shell_org.kde.plasma.desktop", "&Restart")
                                           : i18nd("plasma_shell_org.kde.plasma.desktop", "&Restart Now")
                onClicked: controls.hostRoot.requestReboot(false)
                KeyNavigation.left: rebootButton
                KeyNavigation.right: shutdownButton
                visible: controls.hostRoot.sessionManagement.canShutdown && PackageKit.softwareUpdatePending && (controls.hostRoot.shutdownType === controls.hostRoot.shutdownTypeReboot || controls.showAllOptions)
            }
            LogoutButton {
                id: shutdownButton
                objectName: "shutdownButton"
                icon.name: PackageKit.softwareUpdatePending ? "system-shutdown-update" : "system-shutdown"
                text: {
                    if (PackageKit.softwareUpdatePending) {
                        return i18ndc("plasma_shell_org.kde.plasma.desktop", "@action:button Keep short", "Install Updates and Shut Down")
                    } else {
                        return controls.showAllOptions ? i18nd("plasma_shell_org.kde.plasma.desktop", "&Shut Down")
                                                   : i18nd("plasma_shell_org.kde.plasma.desktop", "&Shut Down Now")
                    }
                }
                onClicked: {
                    controls.hostRoot.requestShutdown(PackageKit.softwareUpdatePending);
                }
                KeyNavigation.left: rebootWithoutUpdatesButton
                KeyNavigation.right: shutdownWithoutUpdatesButton
                focus: controls.hostRoot.shutdownType === controls.hostRoot.shutdownTypeHalt || controls.showAllOptions
                visible: controls.hostRoot.sessionManagement.canShutdown && (controls.hostRoot.shutdownType === controls.hostRoot.shutdownTypeHalt || controls.showAllOptions)
            }
            LogoutButton {
                id: shutdownWithoutUpdatesButton
                objectName: "shutdownWithoutUpdatesButton"
                icon.name: "system-shutdown"
                text: controls.showAllOptions ? i18nd("plasma_shell_org.kde.plasma.desktop", "&Shut Down")
                                           : i18nd("plasma_shell_org.kde.plasma.desktop", "&Shut Down Now")
                onClicked: controls.hostRoot.requestShutdown(false)
                KeyNavigation.left: shutdownButton
                KeyNavigation.right: logoutButton
                focus: controls.hostRoot.shutdownType === controls.hostRoot.shutdownTypeHalt || controls.showAllOptions
                visible: controls.hostRoot.sessionManagement.canShutdown && PackageKit.softwareUpdatePending && (controls.hostRoot.shutdownType === controls.hostRoot.shutdownTypeHalt || controls.showAllOptions)
            }
            LogoutButton {
                id: logoutButton
                objectName: "logoutButton"
                icon.name: "system-log-out"
                text: controls.showAllOptions ? i18nd("plasma_shell_org.kde.plasma.desktop", "&Log Out")
                                          : i18nd("plasma_shell_org.kde.plasma.desktop", "&Log Out Now")
                onClicked: controls.hostRoot.requestLogout()
                KeyNavigation.left: shutdownWithoutUpdatesButton
                KeyNavigation.right: cancelButton
                focus: controls.hostRoot.shutdownType === controls.hostRoot.shutdownTypeNone
                visible: controls.hostRoot.sessionManagement.canLogout && (controls.hostRoot.shutdownType === controls.hostRoot.shutdownTypeNone || controls.showAllOptions)
            }
            LogoutButton {
                id: cancelButton
                objectName: "cancelButton"
                icon.name: "dialog-cancel"
                text: i18nd("plasma_shell_org.kde.plasma.desktop", "&Cancel")
                onClicked: Qt.quit()
                KeyNavigation.left: logoutButton
                KeyNavigation.right: suspendButton
            }
        }
    }
}
