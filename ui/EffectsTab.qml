import QtQuick
import QtQuick.Layouts
import qs.Commons
import qs.Widgets
import "effects"

ColumnLayout {
    id: root
    property var pluginApi
    property var screen
    signal changed()
    signal applyShader(string name)

    property string subTab: "Vidros"

    Layout.fillWidth: true
    spacing: 15

    RowLayout {
        Layout.fillWidth: true; spacing: 4
        Repeater {
            model: ["Vidros", "Textura", "Cor"]
            delegate: NButton {
                text: modelData; Layout.fillWidth: true
                opacity: root.subTab === modelData ? 1.0 : 0.5
                onClicked: root.subTab = modelData
            }
        }
    }

    Rectangle { Layout.fillWidth: true; height: 1; color: "#22333333" }

    // Sub-Aba Vidros
    ColumnLayout {
        visible: root.subTab === "Vidros"
        Layout.fillWidth: true; spacing: 20
        
        NToggle {
            label: "Enable Blur"; checked: pluginApi?.pluginSettings?.hyprBlurEnabled ?? true
            onToggled: v => { pluginApi.pluginSettings.hyprBlurEnabled = v; changed() }
        }

        ColumnLayout {
            Layout.fillWidth: true; spacing: 4
            RowLayout {
                Layout.fillWidth: true
                NText { text: "Blur Size (Intensidade)"; Layout.fillWidth: true }
                NText { text: Math.round(pluginApi?.pluginSettings?.hyprBlurSize ?? 5) + "px"; color: Color.mPrimary; font.bold: true }
            }
            NValueSlider {
                Layout.fillWidth: true; value: pluginApi?.pluginSettings?.hyprBlurSize ?? 5; from: 0; to: 30
                onMoved: v => { pluginApi.pluginSettings.hyprBlurSize = Math.round(Math.max(0, v)); changed() }
            }
        }

        ColumnLayout {
            Layout.fillWidth: true; spacing: 4
            RowLayout {
                Layout.fillWidth: true
                NText { text: "Brightness (Brilho)"; Layout.fillWidth: true }
                NText { text: (pluginApi?.pluginSettings?.hyprBlurBrightness ?? 1.0).toFixed(2); color: Color.mPrimary; font.bold: true }
            }
            NValueSlider {
                Layout.fillWidth: true; value: pluginApi?.pluginSettings?.hyprBlurBrightness ?? 1.0; from: 0.0; to: 2.0
                onMoved: v => { pluginApi.pluginSettings.hyprBlurBrightness = Math.max(0.0, v); changed() }
            }
        }

        NToggle {
            label: "X-Ray (Transparência Profunda)"; checked: pluginApi?.pluginSettings?.hyprBlurXray ?? false
            onToggled: v => { pluginApi.pluginSettings.hyprBlurXray = v; changed() }
        }
    }

    // Sub-Aba Textura (Unificada com Padrões)
    TexturesSubTab {
        visible: root.subTab === "Textura"
        pluginApi: root.pluginApi
        onChanged: root.changed()
        onApplyShader: name => root.applyShader(name)
    }

    // Sub-Aba Cor
    ColorSubTab {
        visible: root.subTab === "Cor"
        pluginApi: root.pluginApi
        screen: root.screen
        onChanged: root.changed()
    }
}
