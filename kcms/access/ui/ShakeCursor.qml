/*
    SPDX-FileCopyrightText: 2024 Vlad Zahorodnii <vlad.zahorodnii@kde.org>

    SPDX-License-Identifier: GPL-2.0-only OR GPL-3.0-only OR LicenseRef-KDE-Accepted-GPL
*/

import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import org.kde.kcmutils as KCMUtils
import org.kde.kirigami as Kirigami

Kirigami.Form {
    Kirigami.FormGroup {
        Kirigami.FormEntry {
            title: i18nc("@label", "Shake pointer to find it:")
            contentItem: QQC2.CheckBox {
                text: i18nc("@option check, Enable shake pointer effect", "Enable")

                KCMUtils.SettingStateBinding {
                    configObject: kcm.shakeCursorSettings
                    settingName: "ShakeCursor"
                }

                checked: kcm.shakeCursorSettings.shakeCursor
                onToggled: kcm.shakeCursorSettings.shakeCursor = checked
            }
        }

        Kirigami.FormEntry {
            title: i18nc("@label Pointer magnification level", "Magnification:")
            contentItem: ColumnLayout {
                Kirigami.FormData.buddyFor: magnificationSlider
                spacing: Kirigami.Units.smallSpacing
                Layout.maximumWidth: Kirigami.Units.gridUnit * 15

                QQC2.Slider {
                    id: magnificationSlider

                    Layout.fillWidth: true

                    KCMUtils.SettingStateBinding {
                        configObject: kcm.shakeCursorSettings
                        settingName: "ShakeCursorMagnification"
                        extraEnabledConditions: kcm.shakeCursorSettings.shakeCursor
                    }

                    from: 2
                    to: 10
                    stepSize: 1
                    Kirigami.StyleHints.tickMarkStepSize: 1
                    snapMode: QQC2.Slider.SnapAlways
                    value: kcm.shakeCursorSettings.shakeCursorMagnification
                    onMoved: kcm.shakeCursorSettings.shakeCursorMagnification = value
                }

                RowLayout {
                    spacing: 0

                    QQC2.Label {
                        text: i18nc("@label Normal pointer size", "Normal")
                        textFormat: Text.PlainText
                    }
                    Item {
                        Layout.fillWidth: true
                    }
                    QQC2.Label {
                        text: i18nc("@label Large pointer size", "Large")
                        textFormat: Text.PlainText
                    }
                }
            }
        }
    }
}
