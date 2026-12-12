import QtQuick
import QtQuick.Layouts
import qs.Common
import qs.Services
import qs.Widgets.common

StyledFlickable {
    id: root

    signal sectionRequested(string section)

    clip: true
    contentWidth: width
    contentHeight: contentColumn.implicitHeight + Metrics.pageMargin * 2

    ColumnLayout {
        id: contentColumn

        width: Math.min(640, Math.max(0, root.width - Metrics.pageMargin * 2))
        x: Math.max(Metrics.pageMargin, (root.width - width) / 2)
        y: Metrics.pageMargin
        spacing: Metrics.spacingL

        SettingsSection {
            id: searchSection0
            Layout.fillWidth: true
            title: searchAnchor0.title
            SettingsSearchAnchor {
                id: searchAnchor0
                target: searchSection0
                declaration:
                    '{"id":"general.section.interface","route":"general","title":"Interface","context":"GeneralOverviewPage","icon":"settings","aliases":[],"source":"GeneralOverviewPage.qml"}'
            }
            iconName: "dashboard"

            SettingsActionRow {
                Layout.fillWidth: true
                iconName: "dock_to_bottom"
                text: SpotlightCatalog.title("general.bar")
                description: qsTr("Screen edge, floating mode, size and spacing")
                trailingIconName: "chevron_right"
                onClicked: root.sectionRequested("bar")
            }

            SettingsActionRow {
                Layout.fillWidth: true
                iconName: "dock_to_bottom"
                text: qsTr("Bottom Dock")
                description: qsTr("Visibility, icon appearance, pinned applications and ordering")
                trailingIconName: "chevron_right"
                onClicked: root.sectionRequested("dock")
            }

            SettingsActionRow {
                Layout.fillWidth: true
                iconName: "side_navigation"
                text: SpotlightCatalog.title("general.sidebar")
                description: qsTr("Position, desktop card layout and clock style")
                trailingIconName: "chevron_right"
                onClicked: root.sectionRequested("sidebar")
            }

            SettingsActionRow {
                Layout.fillWidth: true
                iconName: "search"
                text: "Spotlight"
                description: qsTr("App layout and order, web search and clipboard history")
                trailingIconName: "chevron_right"
                onClicked: root.sectionRequested("spotlight")
            }

            SettingsActionRow {
                Layout.fillWidth: true
                iconName: "blur_on"
                text: SpotlightCatalog.title("general.effects")
                description: qsTr("Opacity and blur strength for panels and windows")
                trailingIconName: "chevron_right"
                onClicked: root.sectionRequested("effects")
            }

            SettingsActionRow {
                Layout.fillWidth: true
                iconName: "animation"
                text: SpotlightCatalog.title("general.animations")
                description: qsTr("Animation switch, speed and individual animations")
                trailingIconName: "chevron_right"
                onClicked: root.sectionRequested("animations")
            }

            SettingsActionRow {
                Layout.fillWidth: true
                iconName: "tab_group"
                text: SpotlightCatalog.title("general.windows")
                description: qsTr("Gaps, column width, decorations, focus and floating windows")
                trailingIconName: "chevron_right"
                onClicked: root.sectionRequested("windows")
            }
        }

        SettingsSection {
            id: searchSection1
            Layout.fillWidth: true
            title: searchAnchor1.title
            SettingsSearchAnchor {
                id: searchAnchor1
                target: searchSection1
                declaration:
                    '{"id":"general.section.system","route":"general","title":"System","context":"GeneralOverviewPage","icon":"settings","aliases":[],"source":"GeneralOverviewPage.qml"}'
            }
            iconName: "settings_suggest"

            SettingsActionRow {
                Layout.fillWidth: true
                iconName: "battery_charging_full"
                text: qsTr("Power management")
                description: qsTr("Battery status, keep awake, automatic locking, display power and sleep")
                trailingIconName: "chevron_right"
                onClicked: root.sectionRequested("power-management")
            }

            SettingsActionRow {
                Layout.fillWidth: true
                iconName: "monitor"
                text: SpotlightCatalog.title("general.displays")
                description: qsTr("Resolution, refresh rate, scaling and night mode")
                trailingIconName: "chevron_right"
                onClicked: root.sectionRequested("displays")
            }

            SettingsActionRow {
                Layout.fillWidth: true
                iconName: "volume_up"
                text: SpotlightCatalog.title("general.sound")
                description: Volume.ready && Volume.outputAvailable ? Volume.sinkName : qsTr(
                                                                          "Output, input, application volume and device profiles")
                trailingIconName: "chevron_right"
                onClicked: root.sectionRequested("sound")
            }

            SettingsActionRow {
                Layout.fillWidth: true
                iconName: UiPreferences.dndEnabled ? "notifications_off" : "notifications"
                text: SpotlightCatalog.title("general.notifications")
                description: UiPreferences.dndEnabled ? qsTr("Do Not Disturb is on") : qsTr(
                                                            "Do Not Disturb, banners and application notifications")
                trailingIconName: "chevron_right"
                onClicked: root.sectionRequested("notifications")
            }

            SettingsActionRow {
                Layout.fillWidth: true
                iconName: "screenshot_monitor"
                text: SpotlightCatalog.title("general.screenshots")
                description: qsTr("Save location and file name")
                trailingIconName: "chevron_right"
                onClicked: root.sectionRequested("screenshots")
            }

            SettingsActionRow {
                Layout.fillWidth: true
                iconName: "mouse"
                text: qsTr("Mouse and cursor")
                description: qsTr("Pointer speed, acceleration, cursor theme and size")
                trailingIconName: "chevron_right"
                onClicked: root.sectionRequested("mouse")
            }

            SettingsActionRow {
                Layout.fillWidth: true
                iconName: "keyboard_alt"
                text: SpotlightCatalog.title("general.keyboard")
                description: qsTr("Layouts, key repeat, Caps Lock and input method")
                trailingIconName: "chevron_right"
                onClicked: root.sectionRequested("keyboard")
            }

            SettingsActionRow {
                Layout.fillWidth: true
                iconName: "keyboard"
                text: SpotlightCatalog.title("general.shortcuts")
                description: qsTr("Key bindings, custom actions and conflict checks")
                trailingIconName: "chevron_right"
                onClicked: root.sectionRequested("shortcuts")
            }

            SettingsActionRow {
                Layout.fillWidth: true
                iconName: "language"
                text: SpotlightCatalog.title("general.language-region")
                description: qsTr("Interface language, weather location, units and time zone")
                trailingIconName: "chevron_right"
                onClicked: root.sectionRequested("language-region")
            }

            SettingsActionRow {
                Layout.fillWidth: true
                iconName: "wifi"
                text: SpotlightCatalog.title("general.network")
                description: NetworkService.available ? NetworkService.activeConnection : qsTr(
                                                            "Network unavailable")
                trailingIconName: "chevron_right"
                onClicked: root.sectionRequested("network")
            }

            SettingsActionRow {
                Layout.fillWidth: true
                iconName: "devices_other"
                text: SpotlightCatalog.title("general.connected-devices")
                description: {
                    if (!BluetoothService.available)
                        return qsTr("Bluetooth unavailable");

                    if (!BluetoothService.enabled)
                        return qsTr("Bluetooth is off");

                    if (BluetoothService.connectedDevices.length === 1)
                        return BluetoothService.connectedDevices[0].name;

                    if (BluetoothService.connectedDevices.length > 1)
                        return qsTr("%1 devices connected").arg(BluetoothService.connectedDevices.length);

                    return qsTr("No Bluetooth devices connected");
                }
                trailingIconName: "chevron_right"
                onClicked: root.sectionRequested("connected-devices")
            }
        }

        SettingsSection {
            id: searchSection2
            Layout.fillWidth: true
            title: searchAnchor2.title
            SettingsSearchAnchor {
                id: searchAnchor2
                target: searchSection2
                declaration:
                    '{"id":"general.section.applications","route":"general","title":"Applications","context":"GeneralOverviewPage","icon":"settings","aliases":[],"source":"GeneralOverviewPage.qml"}'
            }
            iconName: "apps"

            SettingsActionRow {
                Layout.fillWidth: true
                iconName: "rocket_launch"
                text: SpotlightCatalog.title("general.autostart")
                description: qsTr("Apps that start when you sign in")
                trailingIconName: "chevron_right"
                onClicked: root.sectionRequested("autostart")
            }

            SettingsActionRow {
                Layout.fillWidth: true
                iconName: "apps"
                text: SpotlightCatalog.title("general.default-apps")
                description: qsTr("Browser, email, file manager and media players")
                trailingIconName: "chevron_right"
                onClicked: root.sectionRequested("default-apps")
            }
        }
    }
}
