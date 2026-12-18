/*
    SPDX-FileCopyrightText: 2025 Vlad Zahorodnii <vlad.zahorodnii@kde.org>

    SPDX-License-Identifier: GPL-2.0-or-later
*/

pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

import org.kde.kirigami as Kirigami
import org.kde.plasma.landingpage.kcm

ColumnLayout {
    id: root

    Layout.fillWidth: true
    Layout.preferredWidth: Kirigami.Units.gridUnit * 9
    Layout.minimumWidth: 0
    Layout.maximumWidth: Infinity
    Kirigami.Theme.inherit: false
    Kirigami.Theme.colorSet: Kirigami.Theme.View

    required property ButtonGroup group
    property string packageId
    property int variant

    property alias checked: button.checked
    property alias popupEnabled: menuButton.visible
    property alias preview: button.contentItem
    property string text: metaData.name
    property alias card: card

    readonly property alias previewImage: previewImage
    readonly property alias hovered: button.hovered

    signal toggled()
    signal accepted(id: string)

    spacing: Kirigami.Units.smallSpacing

    Kirigami.AbstractCard {
        id: card
        padding: Kirigami.Units.mediumSpacing
        Layout.fillWidth: true
        Layout.preferredHeight: width / 1.6
        Kirigami.Theme.inherit: false
        Kirigami.Theme.colorSet: Kirigami.Theme.View
        Kirigami.Theme.backgroundColor: {
            let factor = 0.0;
            if (button.checked) {
                factor = 1.0;
                if (button.hovered) {
                    factor -= 0.2;
                }
                if (button.activeFocus) {
                    factor -= 0.2;
                }
            } else {
                if (button.hovered) {
                    factor += 0.2;
                }
                if (button.activeFocus) {
                    factor += 0.2;
                }
            }
            return Kirigami.ColorUtils.linearInterpolation(root.Kirigami.Theme.backgroundColor, root.Kirigami.Theme.highlightColor, factor);
        }

        contentItem: AbstractButton {
            id: button

            text: root.text

            ButtonGroup.group: root.group
            checkable: true
            hoverEnabled: true

            Kirigami.Theme.inherit: false
            Kirigami.Theme.colorSet: Kirigami.Theme.View

            padding: 0

            onToggled: root.toggled()

            contentItem: Image {
                id: previewImage
                sourceSize: Qt.size(width * Screen.devicePixelRatio, height * Screen.devicePixelRatio)
                source: metaData.preview
                layer.enabled: true
            }
        }
    }

    Label {
        id: label
        Layout.preferredHeight: menuButton.height
        visible: !root.popupEnabled
        Layout.fillWidth: true
        text: root.text
        textFormat: Text.PlainText
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        wrapMode: Text.Wrap
    }

    // ToolButton doesn't elide its text
    TextMetrics {
        id: elidedText

        font: menuButton.font
        text: root.text
        elide: Text.ElideRight
        elideWidth: root.width - Kirigami.Units.iconSizes.small - Kirigami.Units.largeSpacing * 3 // Leave space for the arrow
    }

    ToolButton {
        id: menuButton

        Layout.alignment: Qt.AlignHCenter
        // Never get wider than the picture, e.g. if the toolbar font is larger than the general one
        Layout.fillWidth: true
        Layout.maximumWidth: implicitWidth
        Accessible.role: Accessible.ButtonMenu
        Accessible.name: root.text
        text: elidedText.elidedText
        down: popup?.visible

        ToolTip.text: root.text
        ToolTip.visible: (hovered || visualFocus) && !down && elidedText.elidedText !== root.text
        ToolTip.delay: Kirigami.Units.toolTipDelay

        property Popup popup
        onClicked: {
            if (popup) {
                popup.close();
            } else {
                popup = popupComponent.createObject(root.parent)
                popup.open();
            }
        }
    }

    Component {
        id: popupComponent

        Popup {
            id: popup
            parent: Overlay.overlay
            x: parent.width/2 - width/2
            y: menuButton.Kirigami.ScenePosition.y + menuButton.height
            implicitHeight: Math.min(contentItem.implicitHeight + topPadding + bottomPadding, Kirigami.Units.gridUnit * 40, root.Window.height - Kirigami.Units.gridUnit * 15)

            focus: true
            popupType: Popup.Item
            padding: 1
            clip: false
            modal: true

            contentItem: ScrollView {
                ScrollBar.horizontal.policy: ScrollBar.AlwaysOff
                contentWidth: listView.implicitWidth
                contentHeight: listView.implicitHeight
                focus: true
                clip: true

                bottomPadding: leftPadding > 0 ? leftPadding : Kirigami.Units.mediumSpacing

                GridView {
                    id: listView
                    Accessible.role: Accessible.List // TODO: remove once Qt sets this automatically
                    Accessible.name: i18nc("@label accessible", "Global theme")
                    focus: true
                    cellWidth: root.width
                    cellHeight: root.height
                    property real maxWidth: root.Window.width - Kirigami.Units.largeSpacing * 2
                    implicitWidth: Math.min(root.width * 4, root.width * Math.floor(maxWidth / root.width))
                    implicitHeight: contentHeight

                    // Note: Make sure this model is not part of the direct instantiation of the main
                    // page, to avoid doing a lot of potentially unnecessary lookup of LookAndFeel
                    // data from disk. In this case, this popup is dynamically created so we only
                    // load data when the popup is visible.
                    model: LookAndFeelModel {
                        variant: root.variant
                    }

                    delegate: ItemDelegate {
                        id: delegate

                        required property string packageId
                        required property string preview
                        required property string name

                        text: name

                        width: GridView.view.cellWidth

                        contentItem: Column {
                            spacing: Kirigami.Units.smallSpacing

                            Image {
                                width: parent.width
                                height: width / 1.6
                                source: delegate.preview
                            }

                            Label {
                                width: parent.width
                                horizontalAlignment: Text.AlignHCenter
                                text: delegate.text
                                textFormat: Text.PlainText
                                elide: Text.ElideRight
                            }
                        }

                        onClicked: {
                            root.accepted(delegate.packageId);
                            popup.close();
                        }
                    }
                }
            }

            background: Kirigami.ShadowedRectangle {
                Kirigami.Theme.inherit: false
                Kirigami.Theme.colorSet: Kirigami.Theme.View

                color: Kirigami.Theme.backgroundColor

                radius: Kirigami.Units.cornerRadius

                border.width: 1
                border.color: Kirigami.ColorUtils.linearInterpolation(Kirigami.Theme.backgroundColor, Kirigami.Theme.textColor, Kirigami.Theme.frameContrast)

                shadow {
                    size: 10
                    yOffset: 2
                    color: Qt.rgba(0, 0, 0, 0.2)
                }
            }

            onAboutToShow: {
                listView.currentIndex = listView.model.indexOf(root.packageId);
            }

            onClosed: {
                if (menuButton.popup) {
                    menuButton.popup.destroy()
                    menuButton.popup = null
                }
            }
        }
    }

    LookAndFeelMetaData {
        id: metaData
        packageId: root.packageId
    }
}
