/*
    SPDX-FileCopyrightText: 2014 Eike Hein <hein@kde.org>
    SPDX-FileCopyrightText: 2015 Kai Uwe Broulik <kde@privat.broulik.de>

    SPDX-License-Identifier: GPL-2.0-or-later
*/

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.extras as PlasmaExtras
import org.kde.iconthemes as KIconThemes
import org.kde.config // for KAuthorized
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM
import org.kde.private.desktopcontainment.folder as Folder

KCM.SimpleKCM {
    id: configIcons

    property bool inPanel: (Plasmoid.location !== PlasmaCore.Types.Floating)

    readonly property bool krunnerAvailable: Folder.KRunnerChecker.krunnerAvailable

    property string cfg_icon: Plasmoid.configuration.icon
    property alias cfg_useCustomIcon: useCustomIcon.checked
    property alias cfg_arrangement: arrangement.currentIndex
    property alias cfg_alignment: alignment.currentIndex
    property bool cfg_locked
    property alias cfg_sortMode: sortMode.mode
    property alias cfg_sortDesc: sortDesc.checked
    property alias cfg_sortDirsFirst: sortDirsFirst.checked
    property alias cfg_toolTips: toolTips.checked
    property alias cfg_selectionMarkers: selectionMarkers.checked
    property alias cfg_renameInline: renameInline.checked
    property alias cfg_popups: popups.checked
    property alias cfg_previews: previews.checked
    property var cfg_previewPlugins
    property alias cfg_viewMode: viewMode.currentIndex
    property alias cfg_iconSize: iconSize.value
    property alias cfg_labelWidth: labelWidth.currentIndex
    property alias cfg_textLines: textLines.value
    property bool cfg_useTypeAhead: Plasmoid.configuration.useTypeAhead

    readonly property bool lockedByKiosk: !KAuthorized.authorize("editable_desktop_icons")

    Kirigami.Form {
        Kirigami.FormGroup {
            Kirigami.FormEntry {
                title: i18nc("@title:group prefix for checkbox + button", "Panel button:")
                visible: configIcons.inPanel
                contentItem: CheckBox {
                    id: useCustomIcon
                    checked: configIcons.cfg_useCustomIcon
                    text: i18nc("@option:check", "Use a custom icon")
                }
                trailingItems: [
                    Button {
                        id: iconButton
                        Layout.minimumWidth: Kirigami.Units.iconSizes.large + Kirigami.Units.smallSpacing * 2
                        Layout.maximumWidth: Layout.minimumWidth
                        Layout.minimumHeight: Layout.minimumWidth
                        Layout.maximumHeight: Layout.minimumWidth

                        checkable: true
                        enabled: useCustomIcon.checked

                        onClicked: {
                            checked = Qt.binding(() =>
                            iconMenu.status === PlasmaExtras.Menu.Open);

                            iconMenu.open(0, height);
                        }

                        Kirigami.Icon {
                            anchors.centerIn: parent
                            width: Kirigami.Units.iconSizes.large
                            height: width
                            source: configIcons.cfg_icon
                        }

                        PlasmaExtras.Menu {
                            id: iconMenu
                            visualParent: iconButton

                            PlasmaExtras.MenuItem {
                                text: i18nc("@item:inmenu Open icon chooser dialog", "Choose…")
                                icon: "document-open-folder"
                                onClicked: iconDialog.open()
                            }

                            PlasmaExtras.MenuItem {
                                text: i18nc("@item:inmenu Reset icon to default", "Clear Icon")
                                icon: "edit-clear"
                                onClicked: configIcons.cfg_icon = "folder-symbolic";
                            }
                        }

                        KIconThemes.IconDialog {
                            id: iconDialog
                            onIconNameChanged: iconName => configIcons.cfg_icon = iconName || "folder-symbolic";
                        }
                    }
                ]
            }
            Kirigami.FormSeparator { visible: configIcons.inPanel }
            Kirigami.FormEntry {
                visible: configIcons.inPanel
                title: i18nc("whether to use icon or list view", "View mode:")
                contentItem: ComboBox {
                    id: viewMode
                    Layout.fillWidth: true
                    model: [i18nc("@item:inlistbox show icons in a list", "List"),
                    i18nc("@item:inlistbox show icons in a grid", "Grid")]
                }
            }
            Kirigami.FormEntry {
                title: i18nc("@label:listbox rows/columns", "Arrangement:")
                visible: !configIcons.inPanel || viewMode.currentIndex === 1 /* Icons mode */
                contentItem: ComboBox {
                    id: arrangement
                    Layout.fillWidth: true


                    model: [
                        i18nc("@item:inlistbox arrangement of icons", "In Rows"),
                        i18nc("@item:inlistbox arrangement of icons", "In Columns"),
                    ]
                }
            }
            Kirigami.FormEntry {
                visible: !configIcons.inPanel || viewMode.currentIndex === 1 /* Icons mode */
                contentItem: ComboBox {
                    id: alignment
                    Layout.fillWidth: true

                    Kirigami.FormData.label: i18nc("@label:listbox, LtR/RtL", "Sort Alignment:")

                    model: {
                        const ltrText = i18nc("@item:inlistbox alignment of icons", "Left-to-Right");
                        const rtlText = i18nc("@item:inlistbox alignment of icons", "Right-to-Left");
                        if (Application.layoutDirection === Qt.LeftToRight) {
                            return [ltrText, rtlText];
                        }
                        else {
                            return [rtlText, ltrText];
                        }
                    }
                }
            }
            Kirigami.FormSeparator { }
            Kirigami.FormEntry {
                title: i18nc("@label:listbox sort items by field", "Sort by:")
                contentItem: ComboBox {
                    id: sortMode
                    Layout.fillWidth: true


                    property int mode
                    // Manual arrangement is only supported on the desktop itself, not in Folder View widgets
                    readonly property bool manualAvailable: Plasmoid.isContainment
                    // FIXME TODO HACK: This maps the combo box list model to the KDirModel::ModelColumns
                    // enum, which should be done in C++.
                    readonly property var indexToMode: manualAvailable ? [-1, 0, 1, 6, 2] : [0, 1, 6, 2]
                    readonly property bool manual: indexToMode[currentIndex] === -1

                    model: (manualAvailable ? [i18nc("@item:inlistbox sort icons manually", "Manual")] : []).concat([
                        i18nc("@item:inlistbox sort icons by name", "Name"),
                        i18nc("@item:inlistbox sort icons by size", "Size"),
                        i18nc("@item:inlistbox sort icons by file type", "Type"),
                        i18nc("@item:inlistbox sort icons by date", "Date")])

                    Component.onCompleted: {
                        if (!manualAvailable && mode === -1) {
                            mode = 0;
                        }
                        currentIndex = indexToMode.indexOf(mode);
                    }
                    onActivated: index => mode = indexToMode[index]
                }
            }
            Kirigami.FormEntry {
                visible: Plasmoid.isContainment
                enabled: !configIcons.lockedByKiosk
                contentItem: CheckBox {
                    id: locked
                    checked: configIcons.cfg_locked || configIcons.lockedByKiosk

                    onCheckedChanged: {
                        if (!configIcons.lockedByKiosk) {
                            configIcons.cfg_locked = checked;
                        }
                    }

                    text: i18nc("@option:check lock icon positions", "Lock in place")
                }
            }
            Kirigami.FormEntry {
                contentItem: CheckBox {
                    id: sortDesc

                    enabled: !sortMode.manual

                    text: i18nc("@option:check sort icons in descending order", "Descending")
                }
            }
            Kirigami.FormEntry {
                contentItem: CheckBox {
                    id: sortDirsFirst
                    enabled: !sortMode.manual
                    text: i18nc("@option:check sort icons with folders first", "Folders first")
                }
            }
        }
        Kirigami.FormGroup {
            visible: !configIcons.inPanel || viewMode.currentIndex === 1 /* Icons mode */
            Kirigami.FormEntry {
                title: i18nc("@label:slider", "Icon size:")
                contentItem: ColumnLayout {
                    Layout.fillWidth: true
                    Slider {
                        id: iconSize

                        Layout.fillWidth: true

                        from: 0
                        to: 9
                        stepSize: 1
                        snapMode: Slider.SnapAlways
                    }
                    RowLayout {
                        Layout.fillWidth: true

                        Label {
                            Layout.alignment: Qt.AlignLeft
                            Layout.fillWidth: true
                            text: i18nc("@item:inrange smallest icon size", "Small")
                        }
                        Label {
                            Layout.alignment: Qt.AlignRight
                            visible: !configIcons.inPanel || viewMode.currentIndex === 1 /* Icons mode */

                            text: i18nc("@item:inrange largest icon size", "Large")
                        }
                    }
                }
            }
            Kirigami.FormEntry {
                title: i18nc("@label:listbox", "Label width:")
                contentItem: ComboBox {
                    id: labelWidth
                    Layout.fillWidth: true


                    model: [
                        i18nc("@item:inlistbox how long a text label should be", "Narrow"),
                        i18nc("@item:inlistbox how long a text label should be", "Medium"),
                        i18nc("@item:inlistbox how long a text label should be", "Wide"),
                    ]
                }
            }
            Kirigami.FormEntry {
                contentItem: SpinBox {
                    id: textLines

                    Kirigami.FormData.label: i18nc("@label:spinbox", "Text lines:")

                    from: 1
                    to: 10
                    stepSize: 1
                }
            }
        }
        Kirigami.FormGroup {
            Kirigami.FormEntry {
                contentItem: CheckBox {
                    id: toolTips

                    Kirigami.FormData.label: i18nc("@title:group prefix for checkbox group", "When hovering over icons:")

                    text: i18nc("@option:check When hovering over icons…", "Show details in tooltip")
                }
            }
            Kirigami.FormEntry {
                visible: Application.styleHints.singleClickActivation
                contentItem: CheckBox {
                    id: selectionMarkers

                    text: i18nc("@option:check When hovering over icons…", "Show selection markers")
                }
            }
            Kirigami.FormEntry {
                visible: !configIcons.inPanel
                contentItem: CheckBox {
                    id: popups

                    text: i18nc("@option:check When hovering over icons…", "Show folder preview popups")
                }
            }

            Kirigami.FormSeparator { }

            ButtonGroup { id: desktopTypingGroup }

            Kirigami.FormEntry {
                title: i18nc("@title:group", "Typing on the desktop:")
                visible: !configIcons.inPanel && configIcons.krunnerAvailable
                contentItem: RadioButton {
                    id: typeAheadRadioButton
                    ButtonGroup.group: desktopTypingGroup
                    text: i18nc("@option:radio Typing on the desktop selects items", "Selects items")
                    checked: configIcons.cfg_useTypeAhead
                    onToggled: if (checked) configIcons.cfg_useTypeAhead = true
                }
            }
            Kirigami.FormEntry {
                visible: !configIcons.inPanel && configIcons.krunnerAvailable
                contentItem: RadioButton {
                    ButtonGroup.group: desktopTypingGroup
                    text: i18nc("@option:radio Typing on the desktop activates KRunner", "Activates KRunner")
                    checked: !configIcons.cfg_useTypeAhead
                    onToggled: if (checked) configIcons.cfg_useTypeAhead = false
                }
            }
            Kirigami.FormSeparator { visible: !configIcons.inPanel && configIcons.krunnerAvailable }
            Kirigami.FormEntry {
                visible: !selectionMarkers.visible
                title: i18nc("@label prefix for checkbox", "Rename:")
                contentItem: CheckBox {
                    id: renameInline
                    text: i18nc("@option:check", "Rename inline by clicking selected item's text")
                }
            }
            Kirigami.FormEntry {
                title: i18nc("@title:group prefix for checkbox and button", "Previews:")
                contentItem: CheckBox {
                    id: previews
                    text: i18nc("@option:check", "Show thumbnails")
                }
                trailingItems: [
                    Button {
                        id: previewSettings

                        icon.name: "configure"
                        text: i18nc("@action:button opens dialog", "Configure…")
                        Accessible.name: i18nc("@action:button opens dialog, accessible", "Configure Preview Plugins…")

                        onClicked: {
                            const component = Qt.createComponent(Qt.resolvedUrl("FolderItemPreviewPluginsDialog.qml"));
                            component.incubateObject(configIcons.Window.window.contentItem, {
                                "previewPlugins": configIcons.cfg_previewPlugins,
                            }, Qt.Asynchronous);
                            component.destroy();
                        }
                    }
                ]
            }
        }
    }
}
