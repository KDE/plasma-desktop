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

KCM.ScrollViewKCM {
    id: configFilter

    property alias cfg_filterMode: filterMode.currentIndex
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
            var types = [];

            for (var i = 0; i < count; ++i) {
                types.push(index(i, 0).data(Qt.UserRole));
            }

            mimeTypesModel.checkedTypes = types;
        }

        function uncheckFiltered() {
            var types = [];

            for (var i = 0; i < count; ++i) {
                types.push(index(i, 0).data(Qt.UserRole));
            }

            mimeTypesModel.checkedTypes = mimeTypesModel.checkedTypes
                .filter(x => types.indexOf(x) === -1);
        }
    }

    forceFooterSeparator: true
    header: Kirigami.Form {
        Kirigami.FormGroup {
            Kirigami.FormEntry {
                title: i18nc("@label:listbox filter mode", "Show:")
                contentItem: ComboBox {
                    id: filterMode
                    model: [
                        i18nc("@item:inlistbox filter mode", "All files"),
                        i18nc("@item:inlistbox filter mode", "Only matching files"),
                        i18nc("@item:inlistbox filter mode", "All files except matching files")]
                }
            }
            Kirigami.FormEntry {
                contentItem: CheckBox {
                    id: showHiddenFiles
                    text: i18nc("@option:check prefix", "Show hidden files")
                }
            }
            Kirigami.FormEntry {
                enabled: (filterMode.currentIndex > 0)
                title: i18nc("@label:textbox", "File name pattern:")
                contentItem: TextField {
                    id: filterPattern
                    inputMethodHints: Qt.ImhNoPredictiveText
                }
            }
        }
    }

    view: ListView {
        id: mimeTypesView
        clip: true
        enabled: (filterMode.currentIndex > 0)

        // Signal the delegates listen to when user presses space to toggle current row.
        signal toggleCurrent()


        model: filteredMimeTypesModel
        property real columnSize: Kirigami.Units.gridUnit * 15
        headerPositioning: ListView.OverlayHeader

        Keys.onSpacePressed: toggleCurrent()

        header: Kirigami.InlineViewHeader {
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
    }
}
