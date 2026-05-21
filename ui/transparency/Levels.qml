import QtQuick
import QtQuick.Layouts
import qs.Commons
import qs.Widgets

ColumnLayout {
    property var pluginApi
    signal changed()

    Layout.fillWidth: true
    spacing: 20

    NText { text: "Opacidade das Janelas"; font.bold: true; color: Color.mPrimary }

    // --- Active Window ---
    ColumnLayout {
        Layout.fillWidth: true
        spacing: 4
        RowLayout {
            Layout.fillWidth: true
            NText { text: "Active Window (Foco)"; Layout.fillWidth: true }
            NText { 
                text: Math.round((pluginApi?.pluginSettings?.hyprActiveOpacity ?? 1.0) * 100) + "%"
                color: Color.mPrimary; font.bold: true 
            }
        }
        NValueSlider {
            Layout.fillWidth: true
            value: pluginApi?.pluginSettings?.hyprActiveOpacity ?? 1.0
            from: 0.1; to: 1.0
            onMoved: v => { 
                const val = Math.max(0.1, Math.min(1.0, v))
                pluginApi.pluginSettings.hyprActiveOpacity = val
                changed() 
            }
        }
        NText { text: "Opacidade da janela que você está usando."; font.pixelSize: 11; color: "#888888" }
    }

    // --- Inactive Window ---
    ColumnLayout {
        Layout.fillWidth: true
        spacing: 4
        RowLayout {
            Layout.fillWidth: true
            NText { text: "Inactive Windows (Fundo)"; Layout.fillWidth: true }
            NText { 
                text: Math.round((pluginApi?.pluginSettings?.hyprInactiveOpacity ?? 1.0) * 100) + "%"
                color: Color.mPrimary; font.bold: true 
            }
        }
        NValueSlider {
            Layout.fillWidth: true
            value: pluginApi?.pluginSettings?.hyprInactiveOpacity ?? 1.0
            from: 0.1; to: 1.0
            onMoved: v => { 
                const val = Math.max(0.1, Math.min(1.0, v))
                pluginApi.pluginSettings.hyprInactiveOpacity = val
                changed() 
            }
        }
        NText { text: "Opacidade das janelas em segundo plano."; font.pixelSize: 11; color: "#888888" }
    }

    // --- Fullscreen Window ---
    ColumnLayout {
        Layout.fillWidth: true
        spacing: 4
        RowLayout {
            Layout.fillWidth: true
            NText { text: "Fullscreen Windows"; Layout.fillWidth: true }
            NText { 
                text: Math.round((pluginApi?.pluginSettings?.hyprFullscreenOpacity ?? 1.0) * 100) + "%"
                color: Color.mPrimary; font.bold: true 
            }
        }
        NValueSlider {
            Layout.fillWidth: true
            value: pluginApi?.pluginSettings?.hyprFullscreenOpacity ?? 1.0
            from: 0.1; to: 1.0
            onMoved: v => { 
                const val = Math.max(0.1, Math.min(1.0, v))
                pluginApi.pluginSettings.hyprFullscreenOpacity = val
                changed() 
            }
        }
        NText { text: "Opacidade de janelas em tela cheia."; font.pixelSize: 11; color: "#888888" }
    }
}
