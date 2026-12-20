/*
    SPDX-FileCopyrightText: 2026 James Graham <james.h.graham@protonmail.com>

    SPDX-License-Identifier: GPL-2.0-only OR GPL-3.0-only OR LicenseRef-KDE-Accepted-GPL
 */

pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts

import org.kde.kirigami.platform as Platform
import org.kde.kirigami.controls as KC
import org.kde.kirigami.forms as Forms
import org.kde.kcmutils as KCMUtils

import org.kde.plasma.private.kcm_recentFiles as RecentFiles

KCMUtils.SimpleKCM {
    id: root

    header: KC.InlineMessage {
        visible: root.KCMUtils.ConfigModule.showError
        position: KC.InlineMessage.Position.Header
        text: i18ndc("kcm_recentFiles", "@error", "Unable to change recent file history settings")
        type: KC.MessageType.Error
    }

    Forms.Form {
        Forms.FormGroup {
            Forms.FormEntry {
                contentItem: QQC2.CheckBox {
                    text: i18ndc("kcm_recentFiles", "@label", "Keep history")
                    checked: kcm.settings.whatToRemember === RecentFiles.WhatToRemember.AllApplications
                    onClicked: kcm.settings.whatToRemember = checked ? RecentFiles.WhatToRemember.AllApplications : RecentFiles.WhatToRemember.NoApplications

                    KCMUtils.SettingStateBinding {
                        configObject: kcm.settings
                        settingName: "whatToRemember"
                    }
                }
            }
            Forms.FormEntry {
                enabled: kcm.settings.whatToRemember === RecentFiles.WhatToRemember.AllApplications
                title: i18ndc("kcm_recentFiles", "@label", "Keep history for:")
                subtitle: i18ndc("kcm_recentFiles", "@label", "This setting only applies to applications that support recent file tracking via KActivityManager")
                contentItem: QQC2.SpinBox {
                    implicitWidth: Platform.Units.gridUnit * 8
                    from: 0
                    wrap: true
                    value: kcm.settings.keepHistoryFor
                    onValueModified: kcm.settings.keepHistoryFor = value

                    readonly property regexp numberExtractionRegExp: /\D*?(-?\d*\.?\d*)\D*$/
                    readonly property string foreverString: i18ndc("kcm_recentFiles", "@option unlimited number of months", "Forever")
                    textFromValue: (value, locale) => {
                        if (value === 0) {
                            return foreverString;
                        }
                        return i18ndcp("kcm_recentFiles", "@option The number of months to remember recent file history", "For %1 month", "For %1 months", Number(value).toLocaleString(locale, 'f', 0))
                    }
                    valueFromText: (text, locale) => {
                        if (text.toLocaleLowerCase(locale.name) === foreverString.toLocaleLowerCase(locale.name)) {
                            return 0;
                        }
                        const num = Number.fromLocaleString(locale, numberExtractionRegExp.exec(text)[1]);
                        // If the value is not valid return the current value.
                        if (Number.isNaN(num)) {
                            return value;
                        }
                        return num;
                    }

                    KCMUtils.SettingStateBinding {
                        configObject: kcm.settings
                        settingName: "keepHistoryFor"
                    }
                }
                trailingItems: QQC2.Button {
                    id: clearButton
                    text: i18ndc("kcm_recentFiles", "@label", "Clear history")
                    icon.source: "edit-clear-all-symbolic"
                    onClicked: {
                        (clearMenuComponent.createObject(clearButton) as QQC2.Menu).open();
                    }

                    Component {
                        id: clearMenuComponent
                        QQC2.Menu {
                            id: clearMenu
                            y: clearButton.implicitHeight
                            QQC2.Action {
                                text: i18ndc("kcm_recentFiles", "@option", "Forget the last hour")
                                onTriggered: clearMenu.forget(1, "h")
                            }
                            QQC2.Action {
                                text: i18ndc("kcm_recentFiles", "@option", "Forget the last two hours")
                                onTriggered: clearMenu.forget(2, "h")
                            }
                            QQC2.Action {
                                text: i18ndc("kcm_recentFiles", "@option", "Forget the last day")
                                onTriggered: clearMenu.forget(1, "d")
                            }
                            QQC2.Action {
                                text: i18ndc("kcm_recentFiles", "@option", "Forget everything")
                                onTriggered: clearMenu.forget(0, "everything")
                            }

                            function forget(amount, type): void {
                                kcm.forget(amount, type);
                            }
                        }
                    }
                }
            }
        }
    }
}
