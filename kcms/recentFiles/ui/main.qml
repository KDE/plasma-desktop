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
                contentItem: QQC2.Label {
                    Layout.fillWidth: true
                    text: i18ndc("kcm_recentFiles", "@label", "The recent file history setting only applies to applications that support recent file tracking via KActivityManager")
                    wrapMode: QQC2.Label.Wrap
                }
            }
            Forms.FormEntry {
                title: i18ndc("kcm_recentFiles", "@label", "Keep history:")
                contentItem: QQC2.RadioButton {
                    text: i18ndc("kcm_recentFiles", "@option", "Never")
                    checked: kcm.settings.whatToRemember === RecentFiles.WhatToRemember.NoApplications
                    onToggled: if (checked) {
                        kcm.settings.whatToRemember = RecentFiles.WhatToRemember.NoApplications;
                    }

                    KCMUtils.SettingHighlighter {
                        highlight: kcm.settings.whatToRemember === RecentFiles.WhatToRemember.NoApplications || kcm.settings.keepHistoryFor === 0
                    }
                }
            }
            Forms.FormEntry {
                contentItem: QQC2.RadioButton {
                    text: i18ndc("kcm_recentFiles", "@option", "Fixed period")
                    checked: kcm.settings.whatToRemember === RecentFiles.WhatToRemember.AllApplications && kcm.settings.keepHistoryFor !== 0
                    onToggled: if (checked) {
                        kcm.settings.whatToRemember = RecentFiles.WhatToRemember.AllApplications;
                        kcm.settings.keepHistoryFor = kcm.settings.defaultKeepHistoryForValue;
                    }

                    KCMUtils.SettingHighlighter {
                        highlight: kcm.settings.whatToRemember === RecentFiles.WhatToRemember.NoApplications || kcm.settings.keepHistoryFor === 0
                    }
                }
            }
            Forms.FormEntry {
                visible: kcm.settings.whatToRemember === RecentFiles.WhatToRemember.AllApplications && kcm.settings.keepHistoryFor !== 0
                contentItem: QQC2.SpinBox {
                    implicitWidth: Platform.Units.gridUnit * 8
                    from: 1
                    value: kcm.settings.keepHistoryFor
                    onValueModified: kcm.settings.keepHistoryFor = value

                    readonly property regexp numberExtractionRegExp: /\D*?(-?\d*\.?\d*)\D*$/
                    textFromValue: (value, locale) => {
                        return i18ndcp("kcm_recentFiles", "@option The number of months to remember recent file history", "For %1 month", "For %1 months", Number(value).toLocaleString(locale, 'f', 0))
                    }
                    valueFromText: (text, locale) => {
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
                    Accessible.role: Accessible.ButtonMenu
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
            Forms.FormEntry {
                contentItem: QQC2.RadioButton {
                    text: i18ndc("kcm_recentFiles", "@option", "Forever")
                    checked: kcm.settings.whatToRemember === RecentFiles.WhatToRemember.AllApplications && kcm.settings.keepHistoryFor == 0
                    onToggled: if (checked) {
                        kcm.settings.whatToRemember = RecentFiles.WhatToRemember.AllApplications;
                        kcm.settings.keepHistoryFor = 0;
                    }

                    KCMUtils.SettingHighlighter {
                        highlight: kcm.settings.whatToRemember === RecentFiles.WhatToRemember.NoApplications || kcm.settings.keepHistoryFor === 0
                    }
                }
            }
        }
    }
}
