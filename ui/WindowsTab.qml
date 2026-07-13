import QtQuick
import QtQuick.Layouts
import qs.Commons
import qs.Widgets
import "windows"

ColumnLayout {
    id: root
    property var pluginApi
    property var screen
    signal changed()

    property string subTab: "Layout"

    Layout.fillWidth: true
    spacing: 15

    RowLayout {
        Layout.fillWidth: true; spacing: 4
        Repeater {
            model: ["Layout", "Forma", "Sombra", "Foco"]
            delegate: NButton {
                text: modelData; Layout.fillWidth: true
                opacity: root.subTab === modelData ? 1.0 : 0.5
                onClicked: root.subTab = modelData
            }
        }
    }

    Rectangle { Layout.fillWidth: true; height: 1; color: "#22333333" }

    function toHex(c) {
        let r = Math.floor(c.r * 255).toString(16).padStart(2, '0')
        let g = Math.floor(c.g * 255).toString(16).padStart(2, '0')
        let b = Math.floor(c.b * 255).toString(16).padStart(2, '0')
        return "#" + r + g + b
    }

    // Sub-Aba Layout (Gaps/Borders)
    ColumnLayout {
        visible: root.subTab === "Layout"
        Layout.fillWidth: true; spacing: 20
        
        ColumnLayout {
            Layout.fillWidth: true; spacing: 4
            RowLayout {
                Layout.fillWidth: true
                NText { text: "Gaps (Windows)"; Layout.fillWidth: true }
                NText { text: Math.round(pluginApi?.pluginSettings?.hyprGaps ?? 5) + "px"; color: Color.mPrimary; font.bold: true }
            }
            NValueSlider {
                Layout.fillWidth: true; value: pluginApi?.pluginSettings?.hyprGaps ?? 5; from: 0; to: 40
                onMoved: v => { pluginApi.pluginSettings.hyprGaps = Math.round(Math.max(0, Math.min(40, v))); changed() }
            }
        }

        ColumnLayout {
            Layout.fillWidth: true; spacing: 4
            RowLayout {
                Layout.fillWidth: true
                NText { text: "Border Size"; Layout.fillWidth: true }
                NText { text: Math.round(pluginApi?.pluginSettings?.hyprBorder ?? 2) + "px"; color: Color.mPrimary; font.bold: true }
            }
            NValueSlider {
                Layout.fillWidth: true; value: pluginApi?.pluginSettings?.hyprBorder ?? 2; from: 0; to: 15
                onMoved: v => { pluginApi.pluginSettings.hyprBorder = Math.round(Math.max(0, Math.min(15, v))); changed() }
            }
        }
    }

    // Sub-Aba Forma (Rounding/Shadows)
    ColumnLayout {
        visible: root.subTab === "Forma"
        Layout.fillWidth: true; spacing: 20

        ColumnLayout {
            Layout.fillWidth: true; spacing: 4
            RowLayout {
                Layout.fillWidth: true
                NText { text: "Window Rounding"; Layout.fillWidth: true }
                NText { text: Math.round(pluginApi?.pluginSettings?.hyprRounding ?? 5) + "px"; color: Color.mPrimary; font.bold: true }
            }
            NValueSlider {
                Layout.fillWidth: true; value: pluginApi?.pluginSettings?.hyprRounding ?? 5; from: 0; to: 30
                onMoved: v => { pluginApi.pluginSettings.hyprRounding = Math.round(Math.max(0, Math.min(30, v))); changed() }
            }
        }

        ColumnLayout {
            Layout.fillWidth: true; spacing: 4
            RowLayout {
                Layout.fillWidth: true
                NText { text: "Curva do Arredondamento"; Layout.fillWidth: true }
                NText { text: (pluginApi?.pluginSettings?.hyprRoundingPower ?? 2.0).toFixed(2); color: Color.mPrimary; font.bold: true }
            }
            NValueSlider {
                Layout.fillWidth: true; value: pluginApi?.pluginSettings?.hyprRoundingPower ?? 2.0; from: 1.0; to: 10.0
                onMoved: v => { pluginApi.pluginSettings.hyprRoundingPower = Math.max(1.0, Math.min(10.0, v)); changed() }
            }
        }
    }

    ColumnLayout {
        visible: root.subTab === "Sombra"
        Layout.fillWidth: true; spacing: 20

        NToggle {
            label: "Shadow Enabled"; checked: pluginApi?.pluginSettings?.hyprShadowEnabled ?? true
            onToggled: v => { pluginApi.pluginSettings.hyprShadowEnabled = v; changed() }
        }

        ColumnLayout {
            Layout.fillWidth: true; spacing: 4
            RowLayout {
                Layout.fillWidth: true
                NText { text: "Shadow Range"; Layout.fillWidth: true }
                NText { text: Math.round(pluginApi?.pluginSettings?.hyprShadowRange ?? 4) + "px"; color: Color.mPrimary; font.bold: true }
            }
            NValueSlider {
                Layout.fillWidth: true; value: pluginApi?.pluginSettings?.hyprShadowRange ?? 4; from: 0; to: 50
                onMoved: v => { pluginApi.pluginSettings.hyprShadowRange = Math.round(Math.max(0, Math.min(50, v))); changed() }
            }
        }

        ColumnLayout {
            Layout.fillWidth: true; spacing: 4
            RowLayout {
                Layout.fillWidth: true
                NText { text: "Shadow Render Power"; Layout.fillWidth: true }
                NText { text: Math.round(pluginApi?.pluginSettings?.hyprShadowRenderPower ?? 3); color: Color.mPrimary; font.bold: true }
            }
            NValueSlider {
                Layout.fillWidth: true; value: pluginApi?.pluginSettings?.hyprShadowRenderPower ?? 3; from: 1; to: 6
                onMoved: v => { pluginApi.pluginSettings.hyprShadowRenderPower = Math.round(Math.max(1, Math.min(6, v))); changed() }
            }
        }

        ColumnLayout {
            Layout.fillWidth: true; spacing: 4
            RowLayout {
                Layout.fillWidth: true
                NText { text: "Shadow Alpha"; Layout.fillWidth: true }
                NText { text: Math.round((pluginApi?.pluginSettings?.hyprShadowAlpha ?? 0.93) * 100) + "%"; color: Color.mPrimary; font.bold: true }
            }
            NValueSlider {
                Layout.fillWidth: true; value: pluginApi?.pluginSettings?.hyprShadowAlpha ?? 0.93; from: 0.0; to: 1.0
                onMoved: v => { pluginApi.pluginSettings.hyprShadowAlpha = Math.max(0.0, Math.min(1.0, v)); changed() }
            }
        }

        ColumnLayout {
            Layout.fillWidth: true; spacing: 8
            NText { text: "Shadow Color"; font.bold: true }
            NColorPicker {
                Layout.fillWidth: true
                screen: root.screen
                selectedColor: pluginApi?.pluginSettings?.hyprShadowColor ?? "#1a1a1a"
                onColorSelected: color => {
                    pluginApi.pluginSettings.hyprShadowColor = root.toHex(color)
                    root.changed()
                }
            }
        }
    }

    ColumnLayout {
        visible: root.subTab === "Foco"
        Layout.fillWidth: true; spacing: 20

        NToggle {
            label: "Dim Inactive Windows"; checked: pluginApi?.pluginSettings?.hyprDimInactive ?? false
            onToggled: v => { pluginApi.pluginSettings.hyprDimInactive = v; changed() }
        }

        ColumnLayout {
            Layout.fillWidth: true; spacing: 4
            RowLayout {
                Layout.fillWidth: true
                NText { text: "Dim Strength"; Layout.fillWidth: true }
                NText { text: Math.round((pluginApi?.pluginSettings?.hyprDimStrength ?? 0.2) * 100) + "%"; color: Color.mPrimary; font.bold: true }
            }
            NValueSlider {
                Layout.fillWidth: true; value: pluginApi?.pluginSettings?.hyprDimStrength ?? 0.2; from: 0.0; to: 1.0
                onMoved: v => { pluginApi.pluginSettings.hyprDimStrength = Math.max(0.0, Math.min(1.0, v)); changed() }
            }
        }

        ColumnLayout {
            Layout.fillWidth: true; spacing: 4
            RowLayout {
                Layout.fillWidth: true
                NText { text: "Dim Special"; Layout.fillWidth: true }
                NText { text: Math.round((pluginApi?.pluginSettings?.hyprDimSpecial ?? 0.2) * 100) + "%"; color: Color.mPrimary; font.bold: true }
            }
            NValueSlider {
                Layout.fillWidth: true; value: pluginApi?.pluginSettings?.hyprDimSpecial ?? 0.2; from: 0.0; to: 1.0
                onMoved: v => { pluginApi.pluginSettings.hyprDimSpecial = Math.max(0.0, Math.min(1.0, v)); changed() }
            }
        }
    }
}
