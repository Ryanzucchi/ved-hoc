import QtQuick
import QtQuick.Layouts
import qs.Commons
import qs.Widgets

ColumnLayout {
    id: root
    property var pluginApi
    signal changed()
    signal applyPreset(real active, real inactive, real blur, bool enabled)

    property string subTab: "Filtros"

    Layout.fillWidth: true
    spacing: 15

    RowLayout {
        Layout.fillWidth: true; spacing: 4
        Repeater {
            model: ["Filtros", "Ajustes", "Rápido"]
            delegate: NButton {
                text: modelData; Layout.fillWidth: true
                opacity: root.subTab === modelData ? 1.0 : 0.5
                onClicked: root.subTab = modelData
            }
        }
    }

    Rectangle { Layout.fillWidth: true; height: 1; color: "#22333333" }

    // Sub-Aba Filtros (Applications)
    ColumnLayout {
        visible: root.subTab === "Filtros"
        Layout.fillWidth: true; spacing: 15
        NText { text: "Permissor de Transparência"; font.bold: true }
        NToggle {
            label: "Terminal (Kitty)"; checked: pluginApi?.pluginSettings?.filterTerminal ?? true
            onToggled: v => { pluginApi.pluginSettings.filterTerminal = v; changed() }
        }
        NToggle {
            label: "Navegadores"; checked: pluginApi?.pluginSettings?.filterBrowser ?? false
            onToggled: v => { pluginApi.pluginSettings.filterBrowser = v; changed() }
        }
        NToggle {
            label: "Global (Tudo)"; checked: pluginApi?.pluginSettings?.filterGlobal ?? false
            onToggled: v => { pluginApi.pluginSettings.filterGlobal = v; changed() }
        }
    }

    // Sub-Aba Ajustes (Levels)
    ColumnLayout {
        visible: root.subTab === "Ajustes"
        Layout.fillWidth: true; spacing: 20
        
        ColumnLayout {
            Layout.fillWidth: true; spacing: 4
            RowLayout {
                Layout.fillWidth: true
                NText { text: "Active Window (Foco)"; Layout.fillWidth: true }
                NText { text: Math.round((pluginApi?.pluginSettings?.hyprActiveOpacity ?? 1.0) * 100) + "%"; color: Color.mPrimary; font.bold: true }
            }
            NValueSlider {
                Layout.fillWidth: true; value: pluginApi?.pluginSettings?.hyprActiveOpacity ?? 1.0; from: 0.1; to: 1.0
                onMoved: v => { pluginApi.pluginSettings.hyprActiveOpacity = Math.max(0.1, Math.min(1.0, v)); changed() }
            }
        }

        ColumnLayout {
            Layout.fillWidth: true; spacing: 4
            RowLayout {
                Layout.fillWidth: true
                NText { text: "Inactive Window (Fundo)"; Layout.fillWidth: true }
                NText { text: Math.round((pluginApi?.pluginSettings?.hyprInactiveOpacity ?? 1.0) * 100) + "%"; color: Color.mPrimary; font.bold: true }
            }
            NValueSlider {
                Layout.fillWidth: true; value: pluginApi?.pluginSettings?.hyprInactiveOpacity ?? 1.0; from: 0.1; to: 1.0
                onMoved: v => { pluginApi.pluginSettings.hyprInactiveOpacity = Math.max(0.1, Math.min(1.0, v)); changed() }
            }
        }

        ColumnLayout {
            Layout.fillWidth: true; spacing: 4
            RowLayout {
                Layout.fillWidth: true
                NText { text: "Fullscreen Window"; Layout.fillWidth: true }
                NText { text: Math.round((pluginApi?.pluginSettings?.hyprFullscreenOpacity ?? 1.0) * 100) + "%"; color: Color.mPrimary; font.bold: true }
            }
            NValueSlider {
                Layout.fillWidth: true; value: pluginApi?.pluginSettings?.hyprFullscreenOpacity ?? 1.0; from: 0.1; to: 1.0
                onMoved: v => { pluginApi.pluginSettings.hyprFullscreenOpacity = Math.max(0.1, Math.min(1.0, v)); changed() }
            }
        }
    }

    // Sub-Aba Rápido (Presets)
    RowLayout {
        visible: root.subTab === "Rápido"
        Layout.fillWidth: true; spacing: 10
        NButton { text: "Glass"; Layout.fillWidth: true; onClicked: applyPreset(0.8, 0.9, 15, true) }
        NButton { text: "Ghost"; Layout.fillWidth: true; onClicked: applyPreset(0.6, 0.7, 10, true) }
        NButton { text: "Solid"; Layout.fillWidth: true; onClicked: applyPreset(1.0, 1.0, 0, false) }
    }
}
