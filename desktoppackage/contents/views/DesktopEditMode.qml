/*
    SPDX-FileCopyrightText: 2024 Marco Martin <mart@kde.org>
    SPDX-FileCopyrightText: 2014 David Edmundson <davidedmundson@kde.org>

    SPDX-License-Identifier: GPL-2.0-or-later
*/

import QtQuick
import QtQuick.Effects
import QtQuick.Layouts

import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.components as PC
import org.kde.kirigami as Kirigami
import org.kde.pipewire as PipeWire
import org.kde.taskmanager as TaskManager
import org.kde.plasma.workspace.components as WorkspaceC

import org.kde.kcmutils as KCM

Item {
    id: editModeItem
    property real centerX: Math.round(editModeUi.x + editModeUi.width/2)
    property real centerY: Math.round(editModeUi.y + editModeUi.height/2)
    property real roundedRootWidth: Math.round(root.width)
    property real roundedRootHeight: Math.round(root.height)

    readonly property bool requestedOpen: containment?.plasmoid.corona.editMode ?? false
    readonly property bool transitionRunning: xAnim.running || scaleAnim.running
    readonly property real desktopScale: editModeUi.scale
    property bool open: false
    property bool animationReady: false
    property bool componentComplete: false

    function updateOpenState(): void {
        if (!requestedOpen) {
            pipeWireStartupTimer.stop();
            open = false;
            return;
        }

        if (!desktop.wallpaperWindowUuid || wallpaperPipeWire.ready) {
            openWhenReady();
        } else {
            animationReady = false;
            open = false;
            pipeWireStartupTimer.restart();
        }
    }

    function openWhenReady(): void {
        if (!requestedOpen) {
            return;
        }
        pipeWireStartupTimer.stop();
        animationReady = true;
        open = true;
    }

    onRequestedOpenChanged: {
        if (componentComplete) {
            updateOpenState();
        }
    }
    Component.onCompleted: {
        // We explicitly want the state to change when opening so we always animate.
        componentComplete = true;
        updateOpenState();
    }

    // Fallback in case pipewire didn't work.
    Timer {
        id: pipeWireStartupTimer
        interval: 1500
        onTriggered: editModeItem.openWhenReady()
    }

    Connections {
        target: wallpaperPipeWire
        function onReadyChanged(): void {
            if (wallpaperPipeWire.ready) {
                editModeItem.openWhenReady();
            }
        }
    }

    WorkspaceC.BackdropWindow {
        id: backdropWindow
        // Cannot change the opacity of the window, so we'll change the background color alpha.
        property real backdropOpacity: editModeItem.open ? 0.7 : 0
        screenName: editModeItem.Screen.name
        // Avoid seeing through to the still fading out backdrop when edit mode animation quits,
        // hence opacity 0 when editModeUi is not visible anymore.
        color: Qt.alpha(Kirigami.Theme.backgroundColor, editModeUi.visible ? backdropOpacity : 0)
        layer: WorkspaceC.BackdropWindow.Layer.Wallpaper
        blurEnabled: true
        visible: editModeUi.visible

        Behavior on backdropOpacity {
            NumberAnimation {
                duration: Kirigami.Units.longDuration
                easing.type: Easing.InOutQuad
            }
        }
    }

    Item {
        id: editModeUi
        // Keep the PipeWire source visible so it starts, but don't show the
        // edit UI or animate it until a frame is available (or the timeout).
        visible: editModeItem.requestedOpen || editModeItem.transitionRunning
        opacity: editModeItem.animationReady ? 1 : 0
        x: Math.round(editModeItem.open ? editModeRect.x + editModeRect.width / 2 - Math.round(root.width) / 2 : 0)
        y: Math.round(editModeItem.open ? editModeRect.y + editModeRect.height / 2 - Math.round(root.height) / 2 + toolBar.height / 2 : 0)
        width: Math.round(root.width)
        height: Math.round(root.height)
        scale: editModeItem.open ? containmentParent.scaleFactor : 1
        Behavior on scale {
            NumberAnimation {
                id: scaleAnim
                duration: Kirigami.Units.longDuration
                easing.type: Easing.InOutQuad
            }
        }

        Kirigami.ShadowedRectangle {
            color: Kirigami.Theme.backgroundColor
            width: Math.round(parent.width)
            height: Math.round(parent.height + toolBar.height + Kirigami.Units.largeSpacing)
            y: - toolBar.height - Kirigami.Units.largeSpacing
            
            // Needed especially for toolbar since containmentParent MouseArea is not covering it. 
            // Do not fill the parent or it will prevent widget interaction
            MouseArea {
                anchors.left: parent.left
                anchors.top: parent.top
                anchors.right: parent.right
                height: toolBar.height
                onClicked: {
                    // Transparent MouseArea to consume clicks and taps on the toolbar area
                    // preventing edit mode exit when clicking on the toolbar
                }
            }

            radius: editModeItem.open ? Kirigami.Units.cornerRadius : 0
            Behavior on radius {
                NumberAnimation {
                    duration: Kirigami.Units.longDuration
                    easing.type: Easing.InOutQuad
                }
            }

            shadow {
                size: Kirigami.Units.gridUnit * 2
                color: Qt.rgba(0, 0, 0, 0.3)
                yOffset: 3
            }
            RowLayout {
                id: toolBar
                LayoutMirroring.enabled: Application.layoutDirection === Qt.RightToLeft
                LayoutMirroring.childrenInherit: true
                spacing: Kirigami.Units.smallSpacing
                anchors {
                    left: parent.left
                    top: parent.top
                    right: parent.right
                    margins: Kirigami.Units.smallSpacing
                }
                Flow {
                    Layout.fillWidth: true
                    Layout.minimumHeight: implicitHeight
                    spacing: Kirigami.Units.smallSpacing
                    PC.ToolButton {
                        id: addWidgetButton
                        property QtObject qAction: containment?.plasmoid.internalAction("add widgets") || null
                        text: qAction?.text
                        icon.name: "view-group-symbolic"
                        onClicked: qAction.trigger()
                    }

                    PC.ToolButton {
                        id: addPanelButton
                        height: addWidgetButton.height
                        property QtObject qAction: containment?.plasmoid.corona.action("add panel") || null
                        text: qAction?.text
                        icon.name: "list-add"
                        Accessible.role: Accessible.ButtonMenu
                        onClicked: containment.plasmoid.corona.showAddPanelContextMenu(mapToGlobal(0, height))
                    }

                    PC.ToolButton {
                        id: manageContainmentsButton
                        property QtObject qAction: containment?.plasmoid.corona.action("manage-containments") || null
                        text: qAction?.text
                        visible: qAction?.visible || false
                        icon.name: "configure-symbolic"
                        onClicked: qAction.trigger()
                    }
                }

                PC.ToolButton {
                    Layout.alignment: Qt.AlignTop

                    visible: Kirigami.Settings.hasTransientTouchInput || Kirigami.Settings.tabletMode

                    icon.name: "overflow-menu"
                    text: i18ndc("plasma_shell_org.kde.plasma.desktop", "@action:button", "More")

                    onClicked: {
                        containment.openContextMenu(mapToGlobal(0, height));
                    }
                }
                PC.ToolButton {
                    Layout.alignment: Qt.AlignTop
                    icon.name: "dialog-ok-symbolic"
                    text: i18ndc("plasma_shell_org.kde.plasma.desktop", "@action:button", "Exit Edit Mode")
                    onClicked: containment.plasmoid.corona.editMode = false
                }
            }
        }

        // The card shows a scaled-down version of the desktop. Show the
        // matching region of the wallpaper window behind the desktop icons.
        Item {
            id: wallpaperBackground
            anchors.fill: parent
            opacity: wallpaperPipeWire.ready ? 1 : 0
            visible: desktop.wallpaperWindowUuid !== ""
            clip: true

            readonly property rect sourceRect: desktop.wallpaperSourceRect
            readonly property bool hasSourceGeometry: sourceRect.width > 0
                && sourceRect.height > 0
                && wallpaperPipeWire.streamSize.width > 0
                && wallpaperPipeWire.streamSize.height > 0
            readonly property real sourceScale: hasSourceGeometry
                ? Math.max(width / (sourceRect.width * wallpaperPipeWire.streamSize.width),
                           height / (sourceRect.height * wallpaperPipeWire.streamSize.height))
                : 0

            layer.enabled: true
            layer.smooth: true
            layer.effect: Kirigami.ShadowedTexture {
                width: wallpaperBackground.width
                height: wallpaperBackground.height
                color: "transparent"

                radius: editModeItem.open ? Kirigami.Units.cornerRadius : 0
                Behavior on radius {
                    NumberAnimation {
                        duration: Kirigami.Units.longDuration
                        easing.type: Easing.InOutQuad
                    }
                }
            }

            PipeWire.PipeWireSourceItem {
                id: wallpaperPipeWire
                objectSerial: wallpaperCast.objectSerial
                width: streamSize.width * wallpaperBackground.sourceScale
                height: streamSize.height * wallpaperBackground.sourceScale
                x: wallpaperBackground.width / 2 - (wallpaperBackground.sourceRect.x + wallpaperBackground.sourceRect.width / 2) * width
                y: wallpaperBackground.height / 2 - (wallpaperBackground.sourceRect.y + wallpaperBackground.sourceRect.height / 2) * height
            }
        }

        TaskManager.ScreencastingRequest {
            id: wallpaperCast
            uuid: desktop.wallpaperWindowUuid
        }

        Behavior on x {
            NumberAnimation {
                id: xAnim
                duration: Kirigami.Units.longDuration
                easing.type: Easing.InOutQuad
            }
        }
        Behavior on y {
            NumberAnimation {
                duration: Kirigami.Units.longDuration
                easing.type: Easing.InOutQuad
            }
        }

        MultiEffect {
            anchors.fill: parent
            source: containment
            layer.enabled: true
            layer.smooth: true
            layer.effect: Kirigami.ShadowedTexture {
                width: editModeItem.roundedRootWidth
                height: editModeItem.roundedRootHeight
                color: "transparent"

                radius: editModeItem.open ? Kirigami.Units.cornerRadius : 0
                Behavior on radius {
                    NumberAnimation {
                        duration: Kirigami.Units.longDuration
                        easing.type: Easing.InOutQuad
                    }
                }
            }
        }
    }
}
