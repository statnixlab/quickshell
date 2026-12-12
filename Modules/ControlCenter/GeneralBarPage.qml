import QtQuick
import QtQuick.Layouts
import qs.Common
import qs.Services
import qs.Widgets.common

StyledFlickable {
    id: root

    readonly property bool horizontalBar: PersonalizationConfig.barPosition === "top"
                                          || PersonalizationConfig.barPosition === "bottom"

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
            flat: true
            title: searchAnchor0.title
            SettingsSearchAnchor {
                id: searchAnchor0
                target: searchSection0
                declaration:
                    '{"id":"general.bar.section.position","route":"general.bar","title":"Position","context":"GeneralBarPage","icon":"dock_to_bottom","aliases":[]}'
            }
            iconName: "dock_to_bottom"

            SettingsRow {
                Layout.fillWidth: true
                title: qsTr("Show bar")
                trailing: StyledSwitch {
                    checked: PersonalizationConfig.barEnabled
                    Accessible.name: qsTr("Show bar")
                    onToggled: PersonalizationConfig.setValue("barEnabled", checked)
                }
            }

            SettingsRow {
                Layout.fillWidth: true
                title: qsTr("Floating")
                trailing: StyledSwitch {
                    checked: PersonalizationConfig.barOverlay
                    Accessible.name: qsTr("Floating")
                    onToggled: PersonalizationConfig.setValue("barOverlay", checked)
                }
            }

            SettingsRow {
                Layout.fillWidth: true
                title: qsTr("Screen edge")

                trailing: EdgePositionSelector {
                    position: PersonalizationConfig.barPosition
                    onPositionSelected: position => {
                        return PersonalizationConfig.setBarPosition(position);
                    }
                }
            }

            SettingsRow {
                Layout.fillWidth: true
                title: qsTr("Distance from screen edge")

                trailing: Text {
                    text: qsTr("%1 px").arg(PersonalizationConfig.barEdgeMargin)
                    color: Appearance.colors.colOnSurfaceVariant
                    font.family: Fonts.numeric
                    font.pixelSize: Typography.bodyMedium.pixelSize
                }
            }

            MaterialSlider {
                Layout.fillWidth: true
                Layout.leftMargin: Metrics.spacingS
                Layout.rightMargin: Metrics.spacingS
                enabled: PersonalizationConfig.ready
                accessibleName: qsTr("Distance from screen edge")
                from: 0
                to: 48
                stepSize: 1
                discrete: true
                value: PersonalizationConfig.barEdgeMargin
                valueSuffix: " px"
                onMoved: value => PersonalizationConfig.setBarEdgeMargin(value, !pressed)
                onCommitted: value => PersonalizationConfig.setBarEdgeMargin(value)
            }
        }

        SettingsSection {
            id: backgroundSection
            Layout.fillWidth: true
            flat: true
            title: backgroundAnchor.title
            iconName: "blur_on"

            SettingsSearchAnchor {
                id: backgroundAnchor
                target: backgroundSection
                declaration:
                    '{"id":"general.bar.section.background","route":"general.bar","title":"Bar background","context":"GeneralBarPage","icon":"blur_on","aliases":["opacity","transparency","blur","shadow"]}'
            }

            SettingsRow {
                Layout.fillWidth: true
                title: qsTr("Follow panel settings")
                trailing: StyledSwitch {
                    checked: PersonalizationConfig.barFollowPanelEffects
                    Accessible.name: qsTr("Follow panel settings")
                    onToggled: PersonalizationConfig.setBarEffects({
                                                                       followPanels: checked
                                                                   })
                }
            }

            GeneralSliderSetting {
                title: qsTr("Background opacity")
                enabled: !PersonalizationConfig.barFollowPanelEffects
                from: 0
                to: 100
                stepSize: 1
                suffix: "%"
                value: PersonalizationConfig.barBackgroundOpacity * 100
                onMoved: value => PersonalizationConfig.setBarEffects({
                                                                          opacity: value / 100
                                                                      }, !pressed)
                onCommitted: PersonalizationConfig.save()
            }

            SettingsRow {
                Layout.fillWidth: true
                title: qsTr("Background blur")
                trailing: StyledSwitch {
                    enabled: !PersonalizationConfig.barFollowPanelEffects && BlurService.available
                             && PersonalizationConfig.barBackgroundOpacity > 0
                             && PersonalizationConfig.barBackgroundOpacity < 1
                    checked: BlurService.barEnabled && PersonalizationConfig.barBackgroundOpacity < 1
                    Accessible.name: qsTr("Background blur")
                    onToggled: PersonalizationConfig.setBarEffects({
                                                                       blur: checked
                                                                   })
                }
            }

            SettingsRow {
                Layout.fillWidth: true
                title: qsTr("Show shadow")
                trailing: StyledSwitch {
                    enabled: !PersonalizationConfig.barFollowPanelEffects
                             && PersonalizationConfig.barBackgroundOpacity > 0
                    checked: PersonalizationConfig.barShadowEnabled
                             && PersonalizationConfig.barBackgroundOpacity > 0
                    Accessible.name: qsTr("Show shadow")
                    onToggled: PersonalizationConfig.setBarEffects({
                                                                       shadow: checked
                                                                   })
                }
            }
        }

        SettingsSection {
            id: sizeSection
            Layout.fillWidth: true
            flat: true
            title: sizeAnchor.title
            iconName: "height"

            SettingsSearchAnchor {
                id: sizeAnchor
                target: sizeSection
                declaration:
                    '{"id":"general.bar.section.size","route":"general.bar","title":"Size","context":"GeneralBarPage","icon":"height","aliases":["Layout height","Layout width","Bar height","Side component height","Bar width","Side component width","Pill height","Pill width"]}'
            }

            SettingsRow {
                Layout.fillWidth: true
                title: root.horizontalBar ? qsTr("Layout height") : qsTr("Layout width")

                trailing: Text {
                    text: qsTr("%1 px").arg(PersonalizationConfig.barThickness)
                    color: Appearance.colors.colOnSurfaceVariant
                    font.family: Fonts.numeric
                    font.pixelSize: Typography.bodyMedium.pixelSize
                }
            }

            MaterialSlider {
                Layout.fillWidth: true
                Layout.leftMargin: Metrics.spacingS
                Layout.rightMargin: Metrics.spacingS
                enabled: PersonalizationConfig.ready
                accessibleName: root.horizontalBar ? qsTr("Layout height") : qsTr("Layout width")
                from: 28
                to: 64
                stepSize: 1
                discrete: true
                value: PersonalizationConfig.barThickness
                valueSuffix: " px"
                onMoved: value => PersonalizationConfig.setBarThickness(value, !pressed)
                onCommitted: value => PersonalizationConfig.setBarThickness(value)
            }

            SettingsRow {
                Layout.fillWidth: true
                title: root.horizontalBar ? qsTr("Side component height") : qsTr("Side component width")

                trailing: Text {
                    text: qsTr("%1 px").arg(PersonalizationConfig.barPillThickness)
                    color: Appearance.colors.colOnSurfaceVariant
                    font.family: Fonts.numeric
                    font.pixelSize: Typography.bodyMedium.pixelSize
                }
            }

            MaterialSlider {
                Layout.fillWidth: true
                Layout.leftMargin: Metrics.spacingS
                Layout.rightMargin: Metrics.spacingS
                enabled: PersonalizationConfig.ready
                accessibleName: root.horizontalBar ? qsTr("Side component height") : qsTr(
                                                         "Side component width")
                from: 24
                to: PersonalizationConfig.barThickness
                stepSize: 1
                discrete: true
                value: PersonalizationConfig.barPillThickness
                valueSuffix: " px"
                onMoved: value => PersonalizationConfig.setBarPillThickness(value, !pressed)
                onCommitted: value => PersonalizationConfig.setBarPillThickness(value)
            }
        }

        SettingsSection {
            id: dimensionsSection
            Layout.fillWidth: true
            flat: true
            title: dimensionsSearchAnchor.title
            iconName: "space_bar"
            SettingsSearchAnchor {
                id: dimensionsSearchAnchor
                target: dimensionsSection
                declaration:
                    '{"id":"general.bar.section.size-spacing","route":"general.bar","title":"Size and spacing","context":"GeneralBarPage","icon":"space_bar","aliases":[]}'
            }

            GeneralSliderSetting {
                title: qsTr("Exclusive zone offset")
                value: PersonalizationConfig.barExclusiveZoneOffset
                from: PersonalizationConfig.barDimensionLimits.exclusiveZoneOffset[1]
                to: PersonalizationConfig.barDimensionLimits.exclusiveZoneOffset[2]
                suffix: qsTr(" px")
                enabled: !PersonalizationConfig.barOverlay
                onMoved: value => PersonalizationConfig.setPanelDimension("bar", "exclusiveZoneOffset", value,
                                                                          !pressed)
                onCommitted: PersonalizationConfig.save()
            }

            GeneralSliderSetting {
                title: qsTr("Inner padding")
                value: PersonalizationConfig.barInnerPadding
                from: PersonalizationConfig.barDimensionLimits.innerPadding[1]
                to: PersonalizationConfig.barDimensionLimits.innerPadding[2]
                suffix: qsTr(" px")
                onMoved: value => PersonalizationConfig.setPanelDimension("bar", "innerPadding", value,
                                                                          !pressed)
                onCommitted: PersonalizationConfig.save()
            }

            GeneralSliderSetting {
                title: qsTr("Inset padding")
                value: PersonalizationConfig.barInsetPadding
                from: PersonalizationConfig.barDimensionLimits.insetPadding[1]
                to: PersonalizationConfig.barDimensionLimits.insetPadding[2]
                suffix: qsTr(" px")
                onMoved: value => PersonalizationConfig.setPanelDimension("bar", "insetPadding", value,
                                                                          !pressed)
                onCommitted: PersonalizationConfig.save()
            }

            GeneralSliderSetting {
                title: qsTr("Bar length padding")
                description: qsTr("Limited by the space required by visible modules.")
                value: PersonalizationConfig.barLengthPadding
                from: PersonalizationConfig.barDimensionLimits.lengthPadding[1]
                to: PersonalizationConfig.barDimensionLimits.lengthPadding[2]
                suffix: qsTr(" px")
                onMoved: value => PersonalizationConfig.setPanelDimension("bar", "lengthPadding", value,
                                                                          !pressed)
                onCommitted: PersonalizationConfig.save()
            }

            GeneralSliderSetting {
                title: qsTr("Module corner radius")
                value: PersonalizationConfig.barModuleRadius
                from: PersonalizationConfig.barDimensionLimits.moduleRadius[1]
                to: PersonalizationConfig.barDimensionLimits.moduleRadius[2]
                suffix: qsTr(" px")
                onMoved: value => PersonalizationConfig.setPanelDimension("bar", "moduleRadius", value,
                                                                          !pressed)
                onCommitted: PersonalizationConfig.save()
            }
        }

        SettingsSection {
            id: searchSection1
            Layout.fillWidth: true
            flat: true
            title: searchAnchor1.title
            SettingsSearchAnchor {
                id: searchAnchor1
                target: searchSection1
                declaration:
                    '{"id":"general.bar.section.components","route":"general.bar","title":"Components","context":"GeneralBarPage","icon":"dock_to_bottom","aliases":[]}'
            }
            iconName: "view_agenda"
            SettingsRow {
                Layout.fillWidth: true
                title: qsTr("Show device names")
                trailing: StyledSwitch {
                    checked: PersonalizationConfig.barShowNames
                    Accessible.name: qsTr("Show device names")
                    onToggled: PersonalizationConfig.setValue("barShowNames", checked)
                }
            }
            SettingsRow {
                Layout.fillWidth: true
                title: qsTr("Show numeric values")
                trailing: StyledSwitch {
                    checked: PersonalizationConfig.barShowValues
                    Accessible.name: qsTr("Show numeric values")
                    onToggled: PersonalizationConfig.setValue("barShowValues", checked)
                }
            }
            supportingText: qsTr("Drag components to reorder them or move them to the other side.")

            SettingsRow {
                Layout.fillWidth: true
                title: root.horizontalBar ? qsTr("Left") : qsTr("Top")

                trailing: SortableMultiSelectField {
                    id: leadingField

                    Layout.preferredWidth: Math.min(380, Math.max(0, root.width - Metrics.pageMargin * 2
                                                                  - 96))

                    values: PersonalizationConfig.barLeadingComponents
                    options: PersonalizationConfig.barComponentOptions
                    zone: "leading"
                    dragCoordinator: dragCoordinator
                    onToggled: componentId => {
                        return PersonalizationConfig.toggleBarComponent(componentId, zone);
                    }
                    onRemoved: componentId => {
                        return PersonalizationConfig.removeBarComponent(componentId);
                    }
                }
            }

            SettingsRow {
                Layout.fillWidth: true
                title: root.horizontalBar ? qsTr("Right") : qsTr("Bottom")

                trailing: SortableMultiSelectField {
                    id: trailingField

                    Layout.preferredWidth: Math.min(380, Math.max(0, root.width - Metrics.pageMargin * 2
                                                                  - 96))

                    values: PersonalizationConfig.barTrailingComponents
                    options: PersonalizationConfig.barComponentOptions
                    zone: "trailing"
                    dragCoordinator: dragCoordinator
                    onToggled: componentId => {
                        return PersonalizationConfig.toggleBarComponent(componentId, zone);
                    }
                    onRemoved: componentId => {
                        return PersonalizationConfig.removeBarComponent(componentId);
                    }
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                Layout.leftMargin: Metrics.spacingS
                Layout.rightMargin: Metrics.spacingS
                spacing: Metrics.spacingS

                Text {
                    Layout.fillWidth: true
                    text: qsTr("Quick settings widgets")
                    color: Appearance.colors.colOnSurface
                    font.family: Fonts.ui
                    font.pixelSize: Typography.bodyLarge.pixelSize
                    font.weight: Font.Medium
                    elide: Text.ElideRight
                }

                SortableMultiSelectField {
                    id: quickSettingsField

                    Layout.fillWidth: true
                    values: PersonalizationConfig.quickSettingsComponents
                    options: PersonalizationConfig.quickSettingsComponentOptions
                    zone: "quickSettings"
                    dragCoordinator: quickSettingsDragCoordinator
                    onToggled: componentId => {
                        return PersonalizationConfig.toggleQuickSettingsComponent(componentId);
                    }
                    onRemoved: componentId => {
                        return PersonalizationConfig.removeQuickSettingsComponent(componentId);
                    }
                }
            }
        }
    }

    BarLayoutDragCoordinator {
        id: dragCoordinator

        anchors.fill: parent
        z: 1000
        fields: [leadingField, trailingField]
        onDropped: (componentId, targetZone, targetIndex) => {
            return PersonalizationConfig.moveBarComponent(componentId, targetZone, targetIndex);
        }
    }

    BarLayoutDragCoordinator {
        id: quickSettingsDragCoordinator

        anchors.fill: parent
        z: 1001
        fields: [quickSettingsField]
        onDropped: (componentId, targetZone, targetIndex) => {
            return PersonalizationConfig.moveQuickSettingsComponent(componentId, targetIndex);
        }
    }
}
