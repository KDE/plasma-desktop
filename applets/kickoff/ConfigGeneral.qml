/*
    SPDX-FileCopyrightText: 2013 David Edmundson <davidedmundson@kde.org>
    SPDX-FileCopyrightText: 2021 Mikel Johnson <mikel5764@gmail.com>
    SPDX-FileCopyrightText: 2022 Nate Graham <nate@kde.org>
    SPDX-FileCopyrightText: 2022 ivan tkachenko <me@ratijas.tk>

    SPDX-License-Identifier: GPL-2.0-or-later
*/

pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2

import org.kde.plasma.core as PlasmaCore
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM
import org.kde.config as KConfig
import org.kde.plasma.plasmoid
import org.kde.plasma.private.kicker as Kicker

KCM.SimpleKCM {
    id: root

    property alias cfg_menuLabel: labelEntry.labelText
    property alias cfg_icon: iconEntry.iconName
    property alias cfg_appNameFormat: appNameFormatEntry.format
    property bool cfg_paneSwap: Plasmoid.configuration.paneSwap
    property int cfg_favoritesDisplay: Plasmoid.configuration.favoritesDisplay
    property int cfg_applicationsDisplay: Plasmoid.configuration.applicationsDisplay
    property alias cfg_alphaSort: alphaSortEntry.sorted
    property var cfg_systemFavorites: String(Plasmoid.configuration.systemFavorites)
    property int cfg_primaryActions: Plasmoid.configuration.primaryActions
    property alias cfg_showActionButtonCaptions: showActionButtonCaptions.checked
    property alias cfg_compactMode: compactModeCheckbox.checked
    property alias cfg_highlightNewlyInstalledApps: highlightNewlyInstalledAppsEntry.highlight
    property alias cfg_showFlatpakEmblem: showFlatpakEmblemCheckbox.checked
    property alias cfg_switchCategoryOnHover: switchCategoryOnHoverCheckbox.checked

    onCfg_menuLabelChanged: {
        // This is to make sure that we always have a icon if there is no text.
        // If the user remove the icon and remove the text, without this, we'll have no icon and no text.
        // This is to force the icon to be there.
        if (!cfg_menuLabel) {
            root.cfg_icon = root.cfg_icon || Kicker.Tools.defaultIconName
        }
    }

    Kirigami.Form {
        Kirigami.FormGroup {
            Kicker.IconEntry {
                id: iconEntry
                hasLabelText: cfg_menuLabel.text != ""
                widgetName: i18nc("@label match translation with Kickoff's metadata.json",
                                  "Application Launcher")
            }
            Kicker.MenuLabelEntry {
                id: labelEntry
            }
        }
        Kirigami.FormGroup {
            Kicker.SortEntry {
                id: alphaSortEntry
                title: i18nc("@title:group", "Behavior:")
            }
            Kicker.HighlightNewEntry {
                id: highlightNewlyInstalledAppsEntry
            }
            Kirigami.FormEntry {
                contentItem: QQC2.CheckBox {
                    id: showFlatpakEmblemCheckbox
                    text: i18nc("@option:check", "Show Flatpak emblem on application icons")
                }
            }
            Kirigami.FormEntry {
                contentItem: QQC2.CheckBox {
                    id: switchCategoryOnHoverCheckbox
                    text: i18nc("@option:check", "Switch sidebar categories when hovering over them")
                }
            }
            Kirigami.FormAction {
                enabled: KConfig.KAuthorized.authorizeControlModule("kcm_plasmasearch")
                action: Kirigami.Action {
                    icon.name: "plasma-search"
                    text: i18nc("@action:button opens plasmasearch kcm", "Configure Search Plugins…")
                    onTriggered: KCM.KCMLauncher.openSystemSettings("kcm_plasmasearch")
                }
            }
        }
        Kirigami.FormGroup {
            Kicker.AppNameFormatEntry {
                id: appNameFormatEntry
            }
            Kirigami.FormSeparator { }
            QQC2.ButtonGroup {
                id: paneSwapGroup
                onCheckedButtonChanged: {
                    if (checkedButton) {
                        root.cfg_paneSwap = checkedButton.index === 1
                    }
                }
            }
            Kirigami.FormEntry {
                title: i18nc("@label:group prefix for radio button group", "Sidebar position:")
                contentItem: QQC2.RadioButton {
                    id: paneSwapOff
                    text: mirrored ? i18nc("@option:radio sidebar position", "Right") : i18nc("option:radio sidebar position", "Left")
                    QQC2.ButtonGroup.group: paneSwapGroup
                    property int index: 0
                    checked: !Plasmoid.configuration.paneSwap
                }
            }
            Kirigami.FormEntry {
                contentItem: QQC2.RadioButton {
                    id: paneSwapOn
                    text: mirrored ? i18nc("@option:radio sidebar position", "Left") : i18nc("@option:radio sidebar position", "Right")
                    QQC2.ButtonGroup.group: paneSwapGroup
                    property int index: 1
                    checked: Plasmoid.configuration.paneSwap
                }
            }
            Kirigami.FormSeparator { }
            QQC2.ButtonGroup {
                id: favoritesDisplayGroup
                onCheckedButtonChanged: {
                    if (checkedButton) {
                        root.cfg_favoritesDisplay = checkedButton.index
                    }
                }
            }
            Kirigami.FormEntry {
                title: i18nc("@title:group prefix for radio button group", "Show favorites:")
                contentItem: QQC2.RadioButton {
                    id: showFavoritesInGrid
                    text: i18nc("@option:radio Part of a sentence: 'Show favorites in a grid'", "In a grid")
                    QQC2.ButtonGroup.group: favoritesDisplayGroup
                    property int index: 0
                    checked: Plasmoid.configuration.favoritesDisplay === index
                }
            }
            Kirigami.FormEntry {
                contentItem: QQC2.RadioButton {
                    id: showFavoritesInList
                    text: i18nc("@option:radio Part of a sentence: 'Show favorites in a list'", "In a list")
                    QQC2.ButtonGroup.group: favoritesDisplayGroup
                    property int index: 1
                    checked: Plasmoid.configuration.favoritesDisplay === index
                }
            }
            Kirigami.FormSeparator { }
            QQC2.ButtonGroup {
                id: applicationsDisplayGroup
                onCheckedButtonChanged: {
                    if (checkedButton) {
                        root.cfg_applicationsDisplay = checkedButton.index
                    }
                }
            }
            Kirigami.FormEntry {
                title: i18nc("@title:group prefix for radio button group", "Show other applications:")
                contentItem: QQC2.RadioButton {
                    id: showAppsInGrid
                    text: i18nc("@option:radio Part of a sentence: 'Show other applications in a grid'", "In a grid")
                    QQC2.ButtonGroup.group: applicationsDisplayGroup
                    property int index: 0
                    checked: Plasmoid.configuration.applicationsDisplay === index
                }
            }
            Kirigami.FormEntry {
                contentItem: QQC2.RadioButton {
                    id: showAppsInList
                    text: i18nc("@option:radio Part of a sentence: 'Show other applications in a list'", "In a list")
                    QQC2.ButtonGroup.group: applicationsDisplayGroup
                    property int index: 1
                    checked: Plasmoid.configuration.applicationsDisplay === index
                }
            }
            Kirigami.FormSeparator { }
            Kirigami.FormEntry {
                title: i18nc("@option", "List items:")
                contentItem: QQC2.CheckBox {
                    id: compactModeCheckbox
                    text: i18nc("@option:check", "Use compact style")
                    checked: Plasmoid.configuration.compactMode
                }
            }
        }
        Kirigami.FormGroup {
            QQC2.ButtonGroup {
                id: radioGroup
                onCheckedButtonChanged: {
                    if (checkedButton) {
                        root.cfg_primaryActions = checkedButton.index
                        root.cfg_systemFavorites = checkedButton.actions
                    }
                }
            }
            Kirigami.FormEntry {
                title: i18nc("@title:group prefix for radio button group", "Show buttons for:")
                contentItem: QQC2.RadioButton {
                    id: powerActionsButton
                    text: i18nc("@option:radio Show buttons for", "Power")
                    QQC2.ButtonGroup.group: radioGroup
                    property string actions: "suspend,hibernate,reboot,shutdown"
                    property int index: 0
                    checked: Plasmoid.configuration.primaryActions === index
                }
            }
            Kirigami.FormEntry {
                contentItem: QQC2.RadioButton {
                    id: sessionActionsButton
                    text: i18nc("@option:radio Show buttons for", "Session")
                    QQC2.ButtonGroup.group: radioGroup
                    property string actions: "lock-screen,logout,save-session,switch-user"
                    property int index: 1
                    checked: Plasmoid.configuration.primaryActions === index
                }
            }
            Kirigami.FormEntry {
                contentItem: QQC2.RadioButton {
                    id: allActionsButton
                    text: i18nc("@option:radio Show buttons for", "Power and session")
                    QQC2.ButtonGroup.group: radioGroup
                    property string actions: "lock-screen,logout,save-session,switch-user,suspend,hibernate,reboot,shutdown"
                    property int index: 3
                    checked: Plasmoid.configuration.primaryActions === index
                }
            }
            Kirigami.FormEntry {
                contentItem: QQC2.CheckBox {
                    id: showActionButtonCaptions
                    text: i18nc("@option:check", "Show action button captions")
                }
            }
        }
    }
}
