/*
    SPDX-FileCopyrightText: 2019 Aleix Pol Gonzalez <aleixpol@kde.org>

    SPDX-License-Identifier: GPL-2.0-only OR GPL-3.0-only OR LicenseRef-KDE-Accepted-GPL
*/
pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls as QQC2

import org.kde.kirigami as Kirigami

import org.kde.kemoji as KEmoji

import org.kde.plasma.emoji

Kirigami.ScrollablePage {
    id: view

    property alias model: emojiGrid.model

    leftPadding: undefined
    rightPadding: undefined
    horizontalPadding: 0
    Keys.onEscapePressed: Qt.quit()

    function copyAndReport(text: string) : void {
        CopyHelper.copyTextToClipboard(text)
        let window = QQC2.ApplicationWindow.window as Kirigami.ApplicationWindow;
        window.showPassiveNotification(i18nc("@info:status passive notification as action feedback, %1 is an emoji", "%1 copied to the clipboard", text))
    }

    QQC2.ActionGroup {
        id: skinToneGroup
        exclusive: true
    }

    actions: [
        Kirigami.Action {
            text: i18nc("@action Search field action", "Search")

            displayComponent: Kirigami.SearchField {
                id: searchField

                inputMethodHints: Qt.ImhNoPredictiveText

                onTextChanged: {
                    forceActiveFocus()
                    emojiGrid.model.searchText = text

                    // Always focus the first item if there is one
                    if (emojiGrid.count === 0) {
                        emojiGrid.currentIndex = -1;
                    } else {
                        emojiGrid.currentIndex = 0;
                    }

                    // If nothing was found, try again with all emojis
                    if (emojiGrid.currentIndex < 0) {
                        view.model.currentCategory = KEmoji.Categories.All
                    }
                }

                Keys.onEscapePressed: event => {
                    if (text) {
                        clear()
                    } else {
                        event.accepted = false
                    }
                }
                Keys.onEnterPressed: event => emojiGrid.currentItem?.Keys.enterPressed(event)
                Keys.onReturnPressed: event => emojiGrid.currentItem?.Keys.returnPressed(event)
                Keys.onDownPressed: event => {
                    emojiGrid.currentIndex = Math.max(emojiGrid.currentIndex, 0)
                    event.accepted = false // pass to KeyNavigation
                }
                KeyNavigation.down: emojiGrid

                Binding {
                    view.Keys.forwardTo: [searchField]
                    emojiGrid.KeyNavigation.up: searchField
                }

                Component.onCompleted: {
                    Qt.callLater(forceActiveFocus);
                }
            }
        },
        Kirigami.Action {
            visible: view.model.currentCategory === KEmoji.Categories.Recent
            enabled: emojiGrid.count > 0
            text: i18nc("@action:button clear emoji history", "Clear History")
            icon.name: "edit-clear-history"
            onTriggered: KEmoji.Dict.clearHistory()
        },
        Kirigami.Action {
            id: tonesAction
            KEmoji.Tone.tone: view.model.toneFilter
            text: i18nc("@action:button Button to open a menu that lets you choose a skin tone", "Skin tone: %1", KEmoji.Tone.exampleUnicode)
            visible: view.model.currentCategory === KEmoji.Categories.All || view.model.currentCategory === KEmoji.Categories.People
        }
    ]

    Instantiator {
        model: KEmoji.Tones.LENGTH

        delegate: Kirigami.Action {
            required property int index

            KEmoji.Tone.tone: index
            QQC2.ActionGroup.group: skinToneGroup
            text: KEmoji.Tone.exampleUnicodeWithName
            Accessible.name: KEmoji.Tone.name
            shortcut: "ctrl+%1".arg(index + 1)
            checkable: true
            checked: view.model.toneFilter === KEmoji.Tone.tone
            onTriggered: view.model.toneFilter = KEmoji.Tone.tone
        }

        onObjectAdded: (index, object) => tonesAction.children = tonesAction.children.concat([object])
    }

    Shortcut {
        sequences: [StandardKey.Copy]
        enabled: emojiGrid.currentItem
        onActivated: {
            emojiGrid.currentItem.Keys.returnPressed(null)
        }
    }

    Component {
        id: menuComponent

        QQC2.Menu {
            id: contextMenu

            required property KEmoji.emoji emoji

            onClosed: destroy()

            //TODO: menu is behind tones popup

            QQC2.MenuItem {
                icon.name: "edit-copy"
                text: i18nc("@item:inmenu", "Copy Character")
                onClicked: view.copyAndReport(contextMenu.emoji)
            }
            QQC2.MenuItem {
                icon.name: "edit-copy"
                text: i18nc("@item:inmenu", "Copy Description")
                onClicked: view.copyAndReport(contextMenu.emoji.name)
            }
        }
    }

    KEmoji.EmojiGrid {
        id: emojiGrid

        onClicked: emoji => view.copyAndReport(emoji)
        onRightClicked: emoji => (menuComponent.createObject(view, {
            emoji: emoji,
        }) as QQC2.Menu).popup()

        Kirigami.PlaceholderMessage {
            anchors.centerIn: parent
            width: parent.width - (Kirigami.Units.largeSpacing * 8)
            text: i18nc("@label placeholder for no emoji found in category", "No Emoji found")
            visible: emojiGrid.count === 0 && view.model.searchText.length > 0
        }
    }
}
