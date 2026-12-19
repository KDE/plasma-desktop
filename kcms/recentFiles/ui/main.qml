/*
 *    SPDX-FileCopyrightText: 2026 James Graham <james.h.graham@protonmail.com>
 *
 *    GPL-2.0-only OR GPL-3.0-only OR LicenseRef-KDE-Accepted-GPL
 */

pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts

import org.kde.kirigami.platform as Platform
import org.kde.kirigami.forms as Forms
import org.kde.kcmutils as KCMUtils

KCMUtils.SimpleKCM {
    id: root

    Forms.Form {
        Forms.FormGroup {
            Forms.FormEntry {
                title: i18ndc("kcm_recentFiles", "@label", "Keep History:")
                subtitle: i18ndc("kcm_recentFiles", "@label", "This setting only applies to applications that support recent file tracking via KActivityManager")
                contentItem: QQC2.SpinBox {
                    implicitWidth: Platform.Units.gridUnit * 8
                    from: 0
                    to: 61
                    wrap: true
                    value: kcm.settings.keepHistoryFor
                    onValueModified: {
                        if (value === 0) {
                            // 2 = no applications
                            kcm.settings.whatToRemember = 2;
                        } else if (kcm.settings.whatToRemember === 2) {
                            // 0 = all applications
                            kcm.settings.whatToRemember = 0;
                        }
                        // There is no real infinite so we set it to int max.
                        kcm.settings.keepHistoryFor = value === 61 ? 2147483647 : value;
                    }

                    readonly property regexp numberExtractionRegExp: /\D*?(-?\d*\.?\d*)\D*$/
                    textFromValue: (value) => {
                        if (value === 0) {
                            return i18ndc("kcm_recentFiles", "@option Do not remember file history", "Never");
                        } else if (value === 61) {
                            return i18ndc("kcm_recentFiles", "@option unlimited number of months", "Forever");
                        }
                        return i18ndcp("kcm_recentFiles", "@option The number of months to remember recent file history", "For %1 month", "For %1 months", value)
                    }
                    valueFromText: (text, locale) => {
                        return Number.fromLocaleString(locale, numberExtractionRegExp.exec(text)[1])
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
