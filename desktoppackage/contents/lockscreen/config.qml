import QtQuick
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM

Kirigami.Form {
    id: configForm

    // TODO Plasma 7: Make this an enum.
    property bool cfg_alwaysShowClock
    property bool cfg_hideClockWhenIdle
    property bool cfg_alwaysShowClockDefault: true
    property bool cfg_hideClockWhenIdleDefault: false

    property Kirigami.FormAlignmentGroup formAlignmentGroup: null

    property alias cfg_showMediaControls: showMediaControls.checked
    property bool cfg_showMediaControlsDefault: false

    Kirigami.FormAlignmentGroup.group: formAlignmentGroup

    Kirigami.FormGroup {
        QQC2.ButtonGroup { id: clockButtonGroup }
        Kirigami.FormEntry {
            title: i18ndc("plasma_shell_org.kde.plasma.desktop", "@label:listbox completes e.g. … Always show", "Clock:")
            contentItem: QQC2.ComboBox {
                model: [
                    i18ndc("plasma_shell_org.kde.plasma.desktop", "@item:inlistbox Clock always shown", "Always show"),
                    i18ndc("plasma_shell_org.kde.plasma.desktop", "@item:inlistbox Clock shown only while unlock prompt is visible", "Show on unlocking prompt"),
                    i18ndc("plasma_shell_org.kde.plasma.desktop", "@item:inlistbox Clock never shown", "Never show")
                ]
                currentIndex: {
                    if (configForm.cfg_alwaysShowClock) {
                        return configForm.cfg_hideClockWhenIdle ? 1 : 0
                    } else {
                        return 2
                    }
                }
                onActivated: index => {
                    configForm.cfg_alwaysShowClock = index === 0 || index === 1
                    configForm.cfg_hideClockWhenIdle = index === 1
                }

                KCM.SettingHighlighter {
                    highlight: configForm.cfg_alwaysShowClock != configForm.cfg_alwaysShowClockDefault
                    || configForm.cfg_hideClockWhenIdle != configForm.cfg_hideClockWhenIdleDefault
                }
            }
        }
        Kirigami.FormEntry {
            title: i18ndc("plasma_shell_org.kde.plasma.desktop",
                          "@title: group UI controls for playback of multimedia content",
                          "Media controls:")
            contentItem: QQC2.CheckBox {
                id: showMediaControls
                text: i18ndc("plasma_shell_org.kde.plasma.desktop",
                             "@option:check",
                             "Show under unlocking prompt")

                KCM.SettingHighlighter {
                    highlight: configForm.cfg_showMediaControlsDefault != configForm.cfg_showMediaControls
                }
            }
        }
    }
}
