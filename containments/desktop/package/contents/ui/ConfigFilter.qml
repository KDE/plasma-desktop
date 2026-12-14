/*
    SPDX-FileCopyrightText: 2014 Eike Hein <hein@kde.org>

    SPDX-License-Identifier: GPL-2.0-or-later
*/
pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

import org.kde.kirigami as Kirigami
import org.kde.private.desktopcontainment.folder as Folder
import org.kde.kitemmodels as KItemModels
import org.kde.kcmutils as KCM
import org.kde.plasma.plasmoid

KCM.ScrollViewKCM {
    id: configFilter

    property alias cfg_nameFilterMode: nameFilterMode.currentIndex
    property alias cfg_typeFilterMode: typeFilterMode.currentIndex
    property alias cfg_filterPattern: filterPattern.text
    property alias cfg_filterMimeTypes: mimeTypesModel.checkedTypes
    property alias cfg_showHiddenFiles: showHiddenFiles.checked

    property string filterText: ""
    onFilterTextChanged: mimeTypesView.currentIndex = -1

    KItemModels.KSortFilterProxyModel {
        id: filteredMimeTypesModel

        sourceModel: Folder.MimeTypesModel {
            id: mimeTypesModel
        }

        filterRegularExpression: RegExp(configFilter.filterText, "i")
        filterRoleName: "name"

        sortRoleName: "name"
        sortOrder: Qt.AscendingOrder

        function checkFiltered() {
            let types = [];

            for (let i = 0; i < count; ++i) {
                types.push(index(i, 0).data(Qt.UserRole));
            }

            mimeTypesModel.checkedTypes = types;
        }

        function uncheckFiltered() {
            let types = [];

            for (let i = 0; i < count; ++i) {
                types.push(index(i, 0).data(Qt.UserRole));
            }

            mimeTypesModel.checkedTypes = mimeTypesModel.checkedTypes
                .filter(x => types.indexOf(x) === -1);
        }
    }

    forceFooterSeparator: true
    header: Kirigami.Form {
        id: form
        property real optimalComboBoxWidth: Math.max(nameFilterMode.implicitWidth, typeFilterMode.implicitWidth)
        Kirigami.FormGroup {
            Kirigami.FormEntry {
                contentItem: CheckBox {
                    id: showHiddenFiles
                    text: i18nc("@option:check prefix", "Show hidden files")
                }
            }
            Kirigami.FormSeparator { }
            Kirigami.FormEntry {
                contentItem: ComboBox {
                    id: nameFilterMode
                    Layout.fillWidth: true
                    Layout.maximumWidth: form.optimalComboBoxWidth
                    model: [
                        i18nc("@option:inlistbox", "Show files with any name"),
                        i18nc("@option:inlistbox", "Show only files names matching"),
                        i18nc("@option:inlistbox", "Hide file names matching")
                    ]
                }
                trailingItems: [
                    TextField {
                        id: filterPattern
                        Layout.fillWidth: true
                        implicitWidth: Kirigami.Units.gridUnit * 10 // keep it somewhat usable if the window is tiny
                        enabled: nameFilterMode.currentIndex > 0
                        inputMethodHints: Qt.ImhNoPredictiveText
                    },
                    Kirigami.ContextualHelpButton {
                        text: i18nc("@info:usagetip", "You can use wildcards to specify file name patterns. Use * to match anything, and ? to match a single character.")
                    }
                ]
            }
            Kirigami.FormEntry {
                id: patternMessageEntry
                fullWidth: true
                visible: configFilter.cfg_nameFilterMode === Plasmoid.configuration.nameFilterModeEnum.HideMatching
                    && (configFilter.cfg_filterPattern === ""  || configFilter.cfg_filterPattern === "*")
                contentItem: Kirigami.InlineMessage {
                    id: patternMessage
                    Layout.fillWidth: true
                    visible: true
                    text: i18nc("@info", "This pattern would always hide all files. Showing files with any name instead.")
                }
            }
            Kirigami.FormSeparator { }
            Kirigami.FormEntry {
                contentItem: ComboBox {
                    id: typeFilterMode
                    Layout.fillWidth: true
                    Layout.maximumWidth: form.optimalComboBoxWidth
                    model: [
                        i18nc("@option:inlistbox", "Show files of any type"),
                        i18nc("@option:inlistbox", "Show only selected file types"),
                        i18nc("@option:inlistbox", "Hide selected file types")
                    ]
                }
                subtitle: {
                    const types = configFilter.cfg_filterMimeTypes;
                    if (configFilter.cfg_typeFilterMode === Plasmoid.configuration.typeFilterModeEnum.NoFilter) {
                        return "";
                    }
                    if (types.length === 0 || (types.length == 1 && types[0] == "")) {
                        return i18nc("@info", "No file types selected; showing all files.")
                    }
                    if (types.length === 1) {
                        return configFilter.cfg_typeFilterMode === Plasmoid.configuration.typeFilterModeEnum.ShowMatching
                            ? i18nc("@info %1 is file (mime) type name", "Showing only %1", types[0])
                            : i18nc("@info %1 is file (mime) type name", "Hiding %1", types[0])
                    }
                    if (configFilter.cfg_typeFilterMode === Plasmoid.configuration.typeFilterModeEnum.ShowMatching) {
                        return i18ncp("@info %1 is total count less 1, %2 alphabetically first file type",
                                      "Showing %2 and %1 other file type.",
                                      "Showing %2 and %1 other file types.",
                                      types.length, types[0], types.length - 1)
                    } else {
                        return i18ncp("@info %1 is total count less 1, %2 alphabetically first file type",
                                      "Hiding %2 and %1 other file type.",
                                      "Hiding %2 and %1 other file types.",
                                      types.length, types[0], types.length - 1)
                    }
                }
            }
        }
    }

    view: ListView {
        id: mimeTypesView
        clip: true

        // Signal the delegates listen to when user presses space to toggle current row.
        signal toggleCurrent()

        model: configFilter.cfg_typeFilterMode === Plasmoid.configuration.typeFilterModeEnum.NoFilter
            ? []
            : filteredMimeTypesModel
        property real columnSize: Kirigami.Units.gridUnit * 15
        headerPositioning: ListView.OverlayHeader

        Keys.onSpacePressed: toggleCurrent()

        header: Kirigami.InlineViewHeader {
            visible: (typeFilterMode.currentIndex > 0)
            width: mimeTypesView.width
            text: i18nc("@title:group listview header", "File Types")
            actions: [
                Kirigami.Action {
                    displayComponent: Kirigami.SearchField {
                        id: mimeFilter
                        Binding {
                            configFilter.filterText: mimeFilter.text
                        }
                    }
                },
                Kirigami.Action {
                    text: i18nc("@action:button tooltip only Select all filetypes", "Select All")
                    icon.name: "edit-select-all"
                    onTriggered: filteredMimeTypesModel.checkFiltered()
                },
                Kirigami.Action {
                    text: i18nc("@action:button tooltip only Select all filetypes", "Select None")
                    icon.name: "edit-select-all"
                    onTriggered: filteredMimeTypesModel.uncheckFiltered()
                },
                Kirigami.Action {
                    text: filteredMimeTypesModel.sortOrder === Qt.AscendingOrder
                        ? i18nc("@action:button changes sort order", "Sorted A-Z")
                        : i18nc("@action:button changes sort order", "Sorted Z-A")
                    icon.name: filteredMimeTypesModel.sortOrder === Qt.AscendingOrder
                        ? "view-sort-ascending-symbolic"
                        : "view-sort-descending-symbolic"
                    displayHint: Kirigami.DisplayHint.IconOnly
                    onTriggered: {
                        onClicked: {
                            filteredMimeTypesModel.sortOrder = filteredMimeTypesModel.sortOrder === Qt.AscendingOrder ? Qt.DescendingOrder : Qt.AscendingOrder;
                            filteredMimeTypesModel.sort(0, filteredMimeTypesModel.sortOrder);
                        }
                    }
                }
            ]
        }

        delegate: Kirigami.CheckSubtitleDelegate {
            id: delegate
            width: mimeTypesView.width
            required property string name
            required property string comment
            required property var decoration

            text: name
            subtitle: comment
            icon.name: decoration
            checked: mimeTypesModel.checkedTypes.indexOf(delegate.name) >= 0

            onToggled: {
                let idx = mimeTypesModel.checkedTypes.indexOf(delegate.name);
                if (idx >= 0) {
                    mimeTypesModel.checkedTypes.splice(idx, 1);
                } else {
                    mimeTypesModel.checkedTypes.push(delegate.name)
                }
            }
        }

        Kirigami.PlaceholderMessage {
            anchors.centerIn: parent
            visible: mimeTypesView.count === 0
            text: i18nc("@info:status keep the wording related to the listbox option above",
                        "Showing files of any type")
            explanation: i18nc("@info:usagetip this refers to the listboc entry Show files of any type",
                               "Change this above to filter by file type")
        }
    }
}
