import QtQuick
import QtQuick.Layouts
import qs.Commons
import qs.Widgets

ColumnLayout {
    property var pluginApi
    signal changed()

    Layout.fillWidth: true
    spacing: 20

    NText { text: "Efeitos de Textura"; font.bold: true; color: Color.mPrimary }

    // --- Grain / Noise ---
    ColumnLayout {
        Layout.fillWidth: true
        spacing: 4
        RowLayout {
            Layout.fillWidth: true
            NText { text: "Grain / Noise (Textura)"; Layout.fillWidth: true }
            NText { 
                text: Math.round((pluginApi?.pluginSettings?.hyprBlurNoise ?? 0.0) * 100) + "%"
                color: Color.mPrimary; font.bold: true 
            }
        }
        NValueSlider {
            Layout.fillWidth: true
            value: pluginApi?.pluginSettings?.hyprBlurNoise ?? 0.0
            from: 0.0; to: 1.0
            onMoved: v => { 
                const val = Math.max(0.0, Math.min(1.0, v))
                pluginApi.pluginSettings.hyprBlurNoise = val
                changed() 
            }
        }
        NText { text: "Adiciona uma textura granulada ao efeito de vidro."; font.pixelSize: 11; color: "#888888" }
    }

    // --- Vibrancy ---
    ColumnLayout {
        Layout.fillWidth: true
        spacing: 4
        RowLayout {
            Layout.fillWidth: true
            NText { text: "Vibrancy"; Layout.fillWidth: true }
            NText { 
                text: Math.round((pluginApi?.pluginSettings?.hyprBlurVibrancy ?? 0.0) * 100) + "%"
                color: Color.mPrimary; font.bold: true 
            }
        }
        NValueSlider {
            Layout.fillWidth: true
            value: pluginApi?.pluginSettings?.hyprBlurVibrancy ?? 0.0
            from: 0.0; to: 1.0
            onMoved: v => { 
                const val = Math.max(0.0, Math.min(1.0, v))
                pluginApi.pluginSettings.hyprBlurVibrancy = val
                changed() 
            }
        }
        NText { text: "Intensifica as cores que passam através do desfoque."; font.pixelSize: 11; color: "#888888" }
    }

    // --- Contrast ---
    ColumnLayout {
        Layout.fillWidth: true
        spacing: 4
        RowLayout {
            Layout.fillWidth: true
            NText { text: "Contrast"; Layout.fillWidth: true }
            NText { 
                text: (pluginApi?.pluginSettings?.hyprBlurContrast ?? 1.0).toFixed(2)
                color: Color.mPrimary; font.bold: true 
            }
        }
        NValueSlider {
            Layout.fillWidth: true
            value: pluginApi?.pluginSettings?.hyprBlurContrast ?? 1.0
            from: 0.0; to: 2.0
            onMoved: v => { 
                const val = Math.max(0.0, Math.min(2.0, v))
                pluginApi.pluginSettings.hyprBlurContrast = val
                changed() 
            }
        }
        NText { text: "Ajusta o contraste do que é visto através da janela."; font.pixelSize: 11; color: "#888888" }
    }
}
