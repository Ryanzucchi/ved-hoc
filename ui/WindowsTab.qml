import QtQuick
import QtQuick.Layouts
import qs.Commons
import qs.Widgets
import "windows"

ColumnLayout {
    id: root
    property var pluginApi
    signal changed()

    property string subTab: "Layout"

    Layout.fillWidth: true
    spacing: 15

    RowLayout {
        Layout.fillWidth: true; spacing: 4
        Repeater {
            model: ["Layout", "Forma"]
            delegate: NButton {
                text: modelData; Layout.fillWidth: true
                opacity: root.subTab === modelData ? 1.0 : 0.5
                onClicked: root.subTab = modelData
            }
        }
    }

    Rectangle { Layout.fillWidth: true; height: 1; color: "#22333333" }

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
                NText { text: "Shadow Range"; Layout.fillWidth: true }
                NText { text: Math.round(pluginApi?.pluginSettings?.hyprShadowRange ?? 4) + "px"; color: Color.mPrimary; font.bold: true }
            }
            NValueSlider {
                Layout.fillWidth: true; value: pluginApi?.pluginSettings?.hyprShadowRange ?? 4; from: 0; to: 50
                onMoved: v => { pluginApi.pluginSettings.hyprShadowRange = Math.round(Math.max(0, Math.min(50, v))); changed() }
            }
        }
    }
}
