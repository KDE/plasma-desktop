/*
    SPDX-FileCopyrightText: 2014 Eike Hein <hein@kde.org>

    SPDX-License-Identifier: GPL-2.0-or-later
*/

import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2

import org.kde.kcmutils as KCMUtils
import org.kde.kirigami as Kirigami
import org.kde.plasma.plasmoid
import org.kde.plasma.private.kicker as Kicker

KCMUtils.SimpleKCM {
    id: configGeneral

    readonly property bool isDash: (Plasmoid.pluginName === "org.kde.plasma.kickerdash")

    property alias cfg_icon: iconEntry.iconName
    property alias cfg_menuLabel: labelEntry.labelText

    property alias cfg_appNameFormat: appNameFormatEntry.format
    property alias cfg_limitDepth: limitDepth.checked
    property alias cfg_alphaSort: alphaSortEntry.sorted
    property alias cfg_showIconsRootLevel: showIconsRootLevel.checked

    property alias cfg_recentOrdering: recentOrdering.currentIndex
    property alias cfg_showRecentApps: showRecentApps.checked
    property alias cfg_showRecentDocs: showRecentDocs.checked
    property alias cfg_showRecentFolders: showRecentFolders.checked

    property alias cfg_highlightNewlyInstalledApps: highlightNewlyInstalledAppsEntry.highlight
    property alias cfg_useExtraRunners: useExtraRunners.checked
    property alias cfg_alignResultsToBottom: alignResultsToBottom.checked
    property alias cfg_forceDarkMode: forceDarkMode.checked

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

                hasLabelText: configGeneral.cfg_menuLabel !== ""
                widgetName: configGeneral.isDash
                ? i18nc("@label match translation with Kicker's metadata.json", "Application Menu")
                : i18nc("@label match translation with Kickerdash's metadata.json in kdeplasma-addons", "Application Dashboard")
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
                visible: !configGeneral.isDash
                contentItem: QQC2.CheckBox {
                    id: limitDepth

                    text: i18nc("@option:check", "Flatten sub-menus to a single level")
                }
            }
            Kirigami.FormSeparator { }
            Kirigami.FormEntry {
                title: i18nc("@title:group prefix for checkbox group", "Search:")
                contentItem: QQC2.CheckBox {
                    id: useExtraRunners

                    text: i18nc("@option:check", "Expand search to bookmarks, files and emails")
                }
            }
        }
        Kirigami.FormGroup {
            Kicker.AppNameFormatEntry {
                id: appNameFormatEntry
            }
            Kirigami.FormEntry {
                visible: !configGeneral.isDash
                title: i18nc("@title:group pair of checkboxes", "Appearance:")
                contentItem: QQC2.CheckBox {
                    id: showIconsRootLevel
                    text: i18nc("@option:check", "Show icons on the root level of the menu")
                }
            }
            Kirigami.FormEntry {
                visible: !configGeneral.isDash
                contentItem: QQC2.CheckBox {
                    id: alignResultsToBottom
                    text: i18nc("@option:check", "Align search results to bottom")
                }
            }
            Kirigami.FormEntry {
                visible: configGeneral.isDash
                title: i18nc("@label prefix for a checkbox toggling Dark Mode", "Appearance:")
                contentItem: QQC2.CheckBox {
                    id: forceDarkMode
                    text: i18nc("@option:check", "Prefer Dark Mode when available")
                }
                trailingItems: [
                    Kirigami.ContextualHelpButton {
                        toolTipText: xi18nc("@info:tooltip", "This feature uses the complementary colors from your colorscheme, which usually feature a dark background.")
                    }
                ]
            }
        }
        Kirigami.FormGroup {
            Kirigami.FormEntry {
                contentItem: QQC2.ComboBox {
                    id: recentOrdering

                    Kirigami.FormData.label: i18nc("@label:listbox", "Show menu entries for:")
                    model: [i18nc("@item:inlistbox Show menu entries for [Recently used | Often used]", "Recently used"), i18nc("@item:inlistbox Show menu entries for [Recently used | Often used]", "Often used")]
                }
            }
            Kirigami.FormEntry {
                contentItem: QQC2.CheckBox {
                    id: showRecentApps

                    text: recentOrdering.currentIndex == 0
                        ? i18nc("@option:check", "Recent applications")
                        : i18nc("@option:check", "Often used applications")
                }
            }
            Kirigami.FormEntry {
                contentItem: QQC2.CheckBox {
                    id: showRecentDocs

                    text: recentOrdering.currentIndex == 0
                        ? i18nc("@option:check", "Recent files")
                        : i18nc("@option:check", "Often used files")
                }
            }
            Kirigami.FormEntry {
                contentItem: QQC2.CheckBox {
                    id: showRecentFolders

                    text: recentOrdering.currentIndex == 0
                        ? i18nc("@option:check", "Recent places")
                        : i18nc("@option:check", "Often used places")
                }
            }
        }
    }
}
