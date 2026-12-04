/*
    SPDX-FileCopyrightText: 2014-2015 Eike Hein <hein@kde.org>

    SPDX-License-Identifier: GPL-2.0-or-later
*/
pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Window
import Qt5Compat.GraphicalEffects

import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.extras as PlasmaExtras

import org.kde.kirigami as Kirigami
import org.kde.plasma.private.containmentlayoutmanager as ContainmentLayoutManager
import org.kde.private.desktopcontainment.folder as Folder

import ".."

ContainmentLayoutManager.ItemContainer {
    id: main

    required property bool blank // TODO: this should be called explicitly isDragging
    required property bool isDir
    required property bool isHidden
    required property bool isLink
    required property bool selected
    required property int index
    required property string size
    required property string linkDestinationUrl
    required property string type
    required property string display
    required property string displayWrapped
    required property url url
    required property var decoration

    property bool isOnRootView: false
    property bool dragImageBeingGenerated
    property point dragStartPosition

    readonly property /*FolderViewDialog*/ Folder.SubDialog popupDialog: loader.item ? loader.item.popupDialog    : null
    readonly property Item iconArea:        loader.item ? loader.item.iconArea       : null
    readonly property Item labelArea:       loader.item ? loader.item.labelArea      : null
    readonly property Item actionsOverlay:  loader.item ? loader.item.actionsOverlay : null
    readonly property real contentHeight:   loader.item ? loader.item.contentHeight : null

    Accessible.name: display
    Accessible.role: Accessible.Canvas

    editModeCondition: ContainmentLayoutManager.ItemContainer.Manual

    activeFocusOnTab:true

    Keys.onPressed: (event) => {
        let candidate = null;
        let distanceHoriz = (x, y, x1, y1) => {
            return Math.abs(x - x1) + Math.abs(y - y1) * 100;
        };
        let distanceVert = (x, y, x1, y1) => {
            return Math.abs(x - x1) * 100 + Math.abs(y - y1);
        };

        if (event.key === Qt.Key_Left) {
            for (let sibling of main.parent.visibleChildren) {
                if (sibling == main || sibling.x >= main.x) {
                    continue;
                }
                if (!candidate || distanceHoriz(sibling.x, sibling.y, main.x, main.y) < distanceHoriz(candidate.x, candidate.y, main.x, main.y)) {
                    candidate = sibling;
                }
            }
        } else if (event.key === Qt.Key_Up) {
            for (let sibling of main.parent.visibleChildren) {
                if (sibling == main || sibling.y >= main.y) {
                    continue;
                }
                if (!candidate || distanceVert(sibling.x, sibling.y, main.x, main.y) < distanceVert(candidate.x, candidate.y, main.x, main.y)) {
                    candidate = sibling;
                }
            }
        } else if (event.key === Qt.Key_Right) {
            for (let sibling of main.parent.visibleChildren) {
                if (sibling == main || sibling.x <= main.x) {
                    continue;
                }
                if (!candidate || distanceHoriz(sibling.x, sibling.y, main.x, main.y) < distanceHoriz(candidate.x, candidate.y, main.x, main.y)) {
                    candidate = sibling;
                }
            }
        } else if (event.key === Qt.Key_Down) {
            for (let sibling of main.parent.visibleChildren) {
                if (sibling == main || sibling.y <= main.y) {
                    continue;
                }
                if (!candidate || distanceVert(sibling.x, sibling.y, main.x, main.y) < distanceVert(candidate.x, candidate.y, main.x, main.y)) {
                    candidate = sibling;
                }
            }
        } else if (event.key === Qt.Key_Enter || event.key === Qt.Key_Return) {
            dir.run(index);
        }

        if (candidate) {
            candidate.forceActiveFocus();
        }
    }

    function cancelDrag() {
        if (layout.draggingItems.indexOf(main) === -1) {
            return;
        }
        x = dragStartPosition.x;
        y = dragStartPosition.y;
        main.layout.positionItem(main);
    }

    onBlankChanged: {
        if (blank) {
            dragStartPosition = Qt.point(x, y);
            layout.draggingItems.push(main);
            main.layout.releaseSpace(main);
        } else if (layout.draggingItems.indexOf(main) !== -1) {
            layout.draggingItems = layout.draggingItems.filter(x => x !== main);
            main.layout.positionItem(main);
            updateDragImage();
        }
    }

    Connections {
        target: dir
        function onMove(x, y, urls) {
            //FIXME: do we have a more efficient way?
            for (const url of urls) {
                if (url === main.url) {
                    main.layout.releaseSpace(main);
                    main.x = x;
                    main.y = y;
                    print(x,y,main.x,main.y)
                    main.layout.positionItem(main);
                    updateDragImage();
                    break;
                }
            }
        }
    }

    function openPopup() {
        if (isDir) {
            loader.item.openPopup();
        }
    }

    function closePopup() {
        if (popupDialog && popupDialog.allowClosing) {
            (popupDialog as FolderViewDialog).requestDestroy();
            loader.item.popupDialog = null;
        }
    }

    function hideToolTip() {
        if (loader.item.toolTip.active) {
            loader.item.toolTip.hideToolTip()
        }
    }

    contentItem: Loader {
        id: loader

        // On the desktop we pad our cellSize to avoid a gap at the right/bottom of the screen.
        // The padding per item is quite small and causes the delegate to be positioned on fractional pixels
        // leading to blurry rendering. The Loader is offset to account for this.
        x: -main.x % 1
        y: -main.y % 1
        width: parent.width
        height: parent.height

        visible: status === Loader.Ready

        active: !main.blank

        sourceComponent: delegateImplementation

        asynchronous: true
    }

    function updateDragImage() {
        if (selected && !blank) {
            main.dragImageBeingGenerated = true;
            loader.grabToImage(result => {
                dir.addItemDragImage(index, main.x + loader.x, main.y + loader.y, loader.width, loader.height, result.image);
                dragImageBeingGenerated = false;
            });
        }
    }

    Component {
        id: delegateImplementation

        MouseArea {
            id: impl

            anchors.fill: parent

            readonly property bool hovered: (main.layout.hoveredItem === main)
            readonly property Item selectionButton: selectionButtonComponent.createObject(actions) as FolderItemActionButton
            readonly property int contentHeight: frameLoader.height + frameLoader.y * 2
            property alias iconArea: icon
            property alias labelArea: label
            property alias actionsOverlay: actions
            property alias toolTip: toolTip
            property /*FolderViewDialog*/ Folder.SubDialog popupDialog: null
            property Item popupButton: null


            property point scenePressPos
            acceptedButtons: Qt.LeftButton | Qt.RightButton
            onPressed: {
                main.forceActiveFocus();
                scenePressPos = mapToItem(null, mouse.x, mouse.y);
                if (!dir.isSelected(main.index)) {
                    if (mouse.modifiers === Qt.ControlModifier) {
                        dir.toggleSelected(index);
                    } else {
                        dir.clearSelection();
                        dir.setSelected(index);
                    }
                }
                if (mouse.button === Qt.RightButton) {
                    dir.openContextMenu(main, mouse.modifiers);
                }
            }
            onPositionChanged: {
                const scenePos = mapToItem(null, mouse.x, mouse.y);
                if (root.isDrag(scenePressPos.x, scenePressPos.y, scenePos.x, scenePos.y)) {
                    dir.dragSelected(scenePressPos.x, scenePressPos.y);
                }
            }
            onClicked: {
                if (mouse.button !== Qt.LeftButton) {
                    return;
                }
                if (Application.styleHints.singleClickActivation || mouse.source === Qt.MouseEventSynthesizedByQt) {
                    if (mouse.modifiers & Qt.AltModifier) {
                        dir.openPropertiesDialog();
                    } else if (!(mouse.modifiers & Qt.ControlModifier)) {
                        dir.run(index);
                    }
                }
            }
            onDoubleClicked: {
                if (mouse.button !== Qt.LeftButton) {
                    return;
                }
                if (!Application.styleHints.singleClickActivation && mouse.source !== Qt.MouseEventSynthesizedByQt) {
                    dir.run(index);
                }
            }

            Connections {
                target: main

                function onSelectedChanged() {
                    if (dir.usedByContainment && main.selected) {
                        main.forceActiveFocus;
                    }
                }
            }

            onHoveredChanged: {
                if (hovered) {
                    if (main.isDir) {
                        if (!main.layout || root.containsDrag) {
                            hoverActivateTimer.restart();
                        }

                        if (Plasmoid.configuration.popups) {
                            popupButton = popupButtonComponent.createObject(actions);
                        }
                    }
                } else if (!hovered) {
                    if (popupDialog != null) {
                        main.closePopup();
                    }

                    if (popupButton) {
                        popupButton.destroy();
                        popupButton = null;
                    }
                }
            }

            function openPopup() {
                if (folderViewDialogComponent.status === Component.Ready) {
                    impl.popupDialog = folderViewDialogComponent.createObject(impl);
                    impl.popupDialog.visualParent = icon;
                    impl.popupDialog.url = Folder.DesktopSchemeHelper.getDesktopUrl(main.linkDestinationUrl);
                    impl.popupDialog.visible = true;
                }
            }

            PlasmaCore.ToolTipArea {
                id: toolTip
                anchors.fill: impl

                active: (Plasmoid.configuration.toolTips || label.truncated)
                        && impl.popupDialog === null
                        && !main.blank
                interactive: false
                location: Plasmoid.location

                icon: main.decoration
                mainText: main.display
                subText: main.type + (main.size == undefined ? "" : "\n" + main.size)

                onContainsMouseChanged:  {
                    if (containsMouse && !main.blank) {
                        Qt.callLater(() => {
                            // Workaround for Qt Bug: https://bugreports.qt.io/browse/QTBUG-117444
                            // In some cases the signal order is reversed:
                            // - first it's delivered to the new object with "true" value
                            // - next it's delivered to the old object with "false" value
                            // In this case when the signal is emitted with "false" (to the old object),
                            // it's also delivered to the "FolderView" which sets the "hoveredItem" to
                            // "null" right after we set it here.
                            // The solution is to call later and check again to make sure if we still contains
                            // mouse and next set the "hoveredItem". In this approach the "FolderView" sets the
                            // old "hoveredItem" to "null" and next we set it to the new item here.
                            if (containsMouse && !main.blank) {
                                main.layout.hoveredItem = main;
                            }
                        })
                    }
                }

                anchors.horizontalCenter: parent.horizontalCenter
                y: frameLoader.y + icon.y
                width: Math.max(icon.paintedWidth, label.paintedWidth)
                height: (label.y + label.paintedHeight) - y
            }

            Loader {
                id: frameLoader

                x: Kirigami.Units.smallSpacing
                y: Kirigami.Units.smallSpacing

                property Item iconShadow: null

                sourceComponent: frameComponent
                active: main.activeFocus || impl.hovered || main.selected
                asynchronous: true

                width: parent.width - (Kirigami.Units.smallSpacing * 2);

                // the smallSpacings are for padding
                height: icon.height + label.implicitHeight + (Kirigami.Units.smallSpacing * 3)

                Kirigami.Icon {
                    id: icon

                    z: 2

                    anchors {
                        top: parent.top
                        horizontalCenter: parent.horizontalCenter
                        topMargin: Kirigami.Units.smallSpacing
                        leftMargin: Kirigami.Units.smallSpacing
                    }

                    width: parent.width - 2 * Kirigami.Units.smallSpacing
                    height: main.layout.iconSize

                    opacity: {
                        if (main.isHidden) {
                            return 0.6;
                        }

                        return 1.0;
                    }

                    animated: false

                    source: main.decoration
                }

                PlasmaExtras.ShadowedLabel {
                    id: label

                    readonly property bool renaming: (editor && editor.targetItem === main)

                    z: 2 // So it's always above the highlight effect

                    anchors {
                        top: icon.bottom
                        horizontalCenter: parent.horizontalCenter
                        topMargin: Kirigami.Units.smallSpacing
                    }
                    width: parent.width - Kirigami.Units.smallSpacing
                    maximumLineCount: Plasmoid.configuration.textLines

                    color: {
                        if (main.isOnRootView) {
                            // In this situation there's a shadow or a background rect, both of which are always black
                            return "white";
                        }

                        if (main.selected) {
                            return Kirigami.Theme.highlightedTextColor;
                        }

                        return Kirigami.Theme.textColor;

                    }
                    visible: !renaming
                    renderShadow: main.isOnRootView && !renaming
                    opacity: main.isHidden ? 0.6 : 1

                    text: main.displayWrapped
                    font.italic: main.isLink
                    wrapMode: (maximumLineCount === 1) ? Text.NoWrap : Text.Wrap
                    horizontalAlignment: Text.AlignHCenter
                }

                Component {
                    id: frameComponent

                    PlasmaExtras.Highlight {
                        // Workaround for a bug where the frameComponent does not
                        // get unloaded when items are dragged to a different
                        // place on the desktop.
                        visible: main.activeFocus || this === frameLoader.item
                        hovered: main.activeFocus || impl.hovered
                        pressed: main.activeFocus || main.selected
                        active: Window.active
                    }
                }

                Component {
                    id: selectionButtonComponent

                    FolderItemActionButton {
                        visible: impl.hovered && Plasmoid.configuration.selectionMarkers && Application.styleHints.singleClickActivation
                        element: main.selected ? "remove" : "add"

                        onClicked: {
                            dir.toggleSelected(main.index);
                            main.forceActiveFocus();
                        }
                    }
                }

                Component {
                    id: popupButtonComponent

                    FolderItemActionButton {
                        visible: main.layout && (impl.popupDialog == null)

                        element: "open"

                        onClicked: {
                            dir.setSelected(main.index);
                            main.forceActiveFocus();
                            main.openPopup();
                        }
                    }
                }

                Component {
                    id: iconShadowComponent

                    DropShadow {
                        anchors.fill: icon

                        z: 1

                        verticalOffset: 1

                        radius: 5.0
                        samples: radius * 2 + 1
                        spread: 0.05

                        color: "black"

                        opacity: main.isHidden ? 0.3 : 0.6

                        source: icon
                    }
                }
            }

            Column {
                id: actions

                visible: {
                    if (main.layout && root.containsDrag) {
                        return false;
                    }

                    if (!main.layout && main.GridView.view.dialog && main.GridView.view.dialog.containsDrag) {
                        return false;
                    }

                    if (main.popupDialog) {
                        return false;
                    }

                    return true;
                }

                anchors {
                    left: frameLoader.left
                    top: frameLoader.top
                }

                width: implicitWidth
                height: implicitHeight
            }

            Component.onCompleted: {
                if (Plasmoid.isContainment && main.layout && root.GraphicsInfo.api === GraphicsInfo.OpenGL) {
                    frameLoader.iconShadow = iconShadowComponent.createObject(frameLoader);
                }
            }
        }
    }
}
