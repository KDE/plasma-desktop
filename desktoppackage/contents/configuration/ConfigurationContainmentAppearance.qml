/*
    SPDX-FileCopyrightText: 2013 Marco Martin <mart@kde.org>

    SPDX-License-Identifier: GPL-2.0-or-later
*/

import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import QtQml

import org.kde.newstuff as NewStuff
import org.kde.kirigami as Kirigami
import org.kde.kcmutils
import org.kde.plasma.plasmoid
import org.kde.plasma.configuration

SimpleKCM {
    id: appearanceRoot
    signal configurationChanged

    leftPadding: 0 // let wallpaper config touch the edges in case there's a List/GridView'
    rightPadding: 0
    bottomPadding: 0

    property string originalWallpaper: ""
    property alias parentLayout: parentLayout
    property bool unsavedChanges: false

    Binding {
        app.pageStack.globalToolBar.separatorVisible: true
    }

    function saveConfig() {
        if (main.currentItem.saveConfig) {
            main.currentItem.saveConfig()
        }
        appearanceRoot.originalWallpaper = configDialog.currentWallpaper
        configDialog.wallpaperConfiguration.keys().forEach(key => {
            if (main.currentItem["cfg_"+key] !== undefined) {
                configDialog.wallpaperConfiguration[key] = main.currentItem["cfg_"+key]
            }
        })
        configDialog.applyWallpaper()
        appearanceRoot.unsavedChanges = false
    }

    function checkUnsavedChanges() {
        const wallpaperConfig = configDialog.wallpaperConfiguration
        if (!wallpaperConfig) {
            return
        }

        const previewSettings = {}
        let configurationChanged = false
        const currentItem = main.currentItem
        wallpaperConfig.keys().forEach(key => {
            const cfgKey = "cfg_" + key
            if (currentItem && cfgKey in currentItem && currentItem[cfgKey] != null) {
                const value = currentItem[cfgKey]
                const changed = wallpaperConfig[key] != null && value != wallpaperConfig[key] && value.toString() != wallpaperConfig[key].toString()
                if (!key.startsWith("PreviewImage") && !key.endsWith("Default")) {
                    configurationChanged = configurationChanged || changed
                }
                if (changed) {
                    previewSettings[key] = value
                }
            }
        })
        appearanceRoot.unsavedChanges = configDialog.currentWallpaper != appearanceRoot.originalWallpaper || configurationChanged
        configDialog.previewWallpaper(previewSettings)
    }

    actions: [
        Kirigami.Action {
            displayComponent: QQC2.ComboBox {
                id: wallpaperComboBox

                function selectCurrentWallpaperPlugin() {
                    currentIndex = indexOfValue(configDialog.currentWallpaper)
                    appearanceRoot.originalWallpaper = currentValue
                    activated(currentIndex)
                }

                model: configDialog.wallpaperConfigModel
                flat: true
                textRole: "name"
                valueRole: "pluginName"
                displayText: i18nc("@label:listbox Wallpaper plugin type, %1 is plugin name, keep short", "Type: %1", currentText)
                // HACK: desktop-style does not give us implicitIndicatorWidth, so guess a gridUnit
                // drop once we no longer care about desktop-style compatibility
                implicitWidth: comboBoxTextMetrics.advanceWidth + Math.round (Math.max(implicitIndicatorWidth, Kirigami.Units.gridUnit * 1.5)) + spacing + leftPadding + rightPadding
                onActivated: {
                    var idx = configDialog.wallpaperConfigModel.index(currentIndex, 0)
                    if (configDialog.currentWallpaper === currentValue && main.sourceFile !== "tbd") {
                        return;
                    }
                    configDialog.currentWallpaper = currentValue
                    main.sourceFile = idx.data(ConfigModel.SourceRole)
                    appearanceRoot.checkUnsavedChanges()
                }
                Component.onCompleted: {
                    selectCurrentWallpaperPlugin();
                }

                Connections {
                    enabled: true
                    target: configDialog.wallpaperConfigModel
                    function onWallpaperPluginsChanged() {
                        wallpaperComboBox.selectCurrentWallpaperPlugin();
                    }
                }

                TextMetrics {
                    id: comboBoxTextMetrics
                    text: wallpaperComboBox.displayText
                }
            }
        },
        NewStuff.Action {
            configFile: "wallpaperplugin.knsrc"
            text: i18ndc("plasma_shell_org.kde.plasma.desktop", "@action:button", "Get New Plugins…")
        }
    ]

    ColumnLayout {
        width: appearanceRoot.availableWidth
        height: Math.max(implicitHeight, appearanceRoot.availableHeight)
        spacing: 0 // unless it's 0 there will be an additional gap between two FormLayouts

        Kirigami.InlineMessage {
            visible: Plasmoid.immutable || animating
            text: i18ndc("plasma_shell_org.kde.plasma.desktop", "@info:status inlinemessage", "Layout changes have been restricted by the system administrator")
            showCloseButton: true
            Layout.fillWidth: true
            Layout.leftMargin: Kirigami.Units.smallSpacing
            Layout.rightMargin: Kirigami.Units.smallSpacing
            Layout.bottomMargin: Kirigami.Units.smallSpacing * 2 // we need this because ColumnLayout's spacing is 0
        }

        Kirigami.FormLayout { // kept for backward compatibility with plugins
            id: parentLayout // needed for twinFormLayouts to work in wallpaper plugins
            twinFormLayouts: main.currentItem.formLayout || []
            Layout.fillWidth: true
        }

        Item {
            id: emptyConfig
        }

        QQC2.StackView {
            id: main

            implicitHeight: main.empty ? 0 : currentItem.implicitHeight

            Layout.fillHeight: true;
            Layout.fillWidth: true;

            // Bug 360862: if wallpaper has no config, sourceFile will be ""
            // so we wouldn't load emptyConfig and break all over the place
            // hence set it to some random value initially
            property string sourceFile: "tbd"

            onSourceFileChanged: loadSourceFile()

            function loadSourceFile() {
                const wallpaperConfig = configDialog.wallpaperConfiguration
                // BUG 407619: wallpaperConfig can be null before calling `ContainmentItem::loadWallpaper()`
                if (wallpaperConfig && sourceFile) {
                    var props = {
                        "configDialog": configDialog,
                        "wallpaperConfiguration": Qt.binding(() => configDialog.wallpaperConfiguration)
                    }

                    // Some third-party wallpaper plugins need the config keys to be set initially.
                    // We should not break them within one Plasma major version, but setting everything
                    // will lead to an error message for every unused property (and some, like KConfigXT
                    // default values, are used by almost no plugin configuration). We load the config
                    // page in a temp variable first, then use that to figure out which ones we need to
                    // set initially.
                    // TODO Plasma 7: consider whether we can drop this workaround
                    const temp = Qt.createComponent(Qt.resolvedUrl(sourceFile)).createObject(appearanceRoot, props)
                    wallpaperConfig.keys().forEach(key => {
                        const cfgKey = "cfg_" + key;
                        if (cfgKey in temp) {
                            props[cfgKey] = wallpaperConfig[key]
                        }
                    })
                    temp.destroy()

                    var newItem = replace(Qt.resolvedUrl(sourceFile), props)

                    wallpaperConfig.keys().forEach(key => {
                        const cfgKey = "cfg_" + key;
                        if (cfgKey in newItem) {
                            let changedSignal = main.currentItem[cfgKey + "Changed"]
                            if (changedSignal) {
                                changedSignal.connect(appearanceRoot.checkUnsavedChanges)
                            }
                        }
                    });

                    const configurationChangedSignal = newItem.configurationChanged
                    if (configurationChangedSignal) {
                        configurationChangedSignal.connect(appearanceRoot.configurationChanged)
                    }
                } else {
                    replace(emptyConfig)
                }
                // TODO checkUnsavedChanges()?
            }
        }

        Kirigami.Separator {
            Layout.fillWidth: true
        }
    }
}
