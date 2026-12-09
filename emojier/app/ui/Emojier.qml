/*
    SPDX-FileCopyrightText: 2019 Aleix Pol Gonzalez <aleixpol@kde.org>

    SPDX-License-Identifier: GPL-2.0-only OR GPL-3.0-only OR LicenseRef-KDE-Accepted-GPL
*/
pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls as QQC2

import org.kde.kirigami as Kirigami
import org.kde.config as KConfig

import org.kde.kemoji as KEmoji

import org.kde.plasma.emoji

Kirigami.ApplicationWindow {
    id: window

    readonly property CategoryPage currentPage: window.pageStack.currentItem as CategoryPage


    minimumWidth: Math.round(minimumHeight * 1.25)
    // minimumHeight is set in Component.onCompleted to avoid a binding loop

    width: Kirigami.Units.gridUnit * 27
    height: Kirigami.Units.gridUnit * 25

    pageStack.initialPage: CategoryPage {}

    KConfig.WindowStateSaver {
        configGroupName: "MainWindow"
    }

    //TODO: or does this work automagically
    function addToRecents(text: string, description: string): void {
        recentEmojiModel.includeRecent(text, description);
    }

    globalDrawer: Kirigami.GlobalDrawer {
        id: drawer

        collapsible: true
        showHeaderWhenCollapsed: true
        collapseButtonVisible: false
        collapsed: true
        modal: false

        header: Kirigami.AbstractApplicationHeader {
            leftPadding: Kirigami.Units.smallSpacing
            rightPadding: Kirigami.Units.smallSpacing

            QQC2.ToolButton {
                anchors.left: parent.left
                anchors.right: parent.right
                text: drawer.collapsed ? "" : qsTr("Close Sidebar")
                icon.name: {
                    if (drawer.collapsed) {
                        return Application.layoutDirection === Qt.RightToLeft ? "sidebar-expand-right" : "sidebar-expand-left";
                    } else {
                        return Application.layoutDirection === Qt.RightToLeft ? "sidebar-collapse-right" : "sidebar-collapse-left";
                    }
                }

                onClicked: drawer.collapsed = !drawer.collapsed

                QQC2.ToolTip.visible: drawer.collapsed && (Kirigami.Settings.tabletMode ? pressed : hovered)
                QQC2.ToolTip.text: qsTr("Open Sidebar")
                QQC2.ToolTip.delay: Kirigami.Units.toolTipDelay
            }
        }

        Instantiator {
            id: instantiator

            model: KEmoji.Dict.categoryModel
            delegate: Kirigami.Action {
                required property int modelData

                checked: window.currentPage.model.currentCategory === modelData
                KEmoji.Category.category: modelData
                text: KEmoji.Category.name
                icon.name: KEmoji.Category.iconName
                displayHint: Kirigami.DisplayHint.IconOnly

                onTriggered: window.currentPage.model.currentCategory = modelData
            }

            onObjectAdded: (index, object) => drawer.actions.push(object)
        }
    }

    Component.onCompleted: {
        // Correct height required for no scrolling — drawer's header's
        // implicit height is used instead of height, so add the difference
        // rounded up to avoid being too small with fractional explicit sizes.
        // Set imperatively to avoid binding loop
        window.minimumHeight = Qt.binding( () => {
            return drawer.contentHeight + (Math.ceil(drawer.header.height) - drawer.header.implicitHeight)
        })
    }
}
