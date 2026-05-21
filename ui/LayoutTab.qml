import QtQuick
import QtQuick.Layouts
import qs.Commons
import qs.Widgets

ColumnLayout {
    property var pluginApi
    signal changed()

    Layout.fillWidth: true
    spacing: 20

    NText { text: "Hyprland Layout"; font.bold: true; color: Color.mPrimary }

    // --- Gaps ---
    ColumnLayout {
        Layout.fillWidth: true
        spacing: 4
        RowLayout {
            Layout.fillWidth: true
            NText { text: "Gaps (Espaçamento)"; Layout.fillWidth: true }
            NText { 
                text: Math.round(pluginApi?.pluginSettings?.hyprGaps ?? 5) + "px"
                color: Color.mPrimary; font.bold: true 
            }
        }
        NValueSlider {
            Layout.fillWidth: true
            value: pluginApi?.pluginSettings?.hyprGaps ?? 5
            from: 0; to: 40
            onMoved: v => { 
                const val = Math.round(Math.max(0, Math.min(40, v)))
                pluginApi.pluginSettings.hyprGaps = val
                changed() 
            }
        }
        NText { 
            text: "Define o espaço entre as janelas e as bordas da tela."; 
            font.pixelSize: 11; color: "#888888"; Layout.fillWidth: true 
        }
    }

    // --- Border Size ---
    ColumnLayout {
        Layout.fillWidth: true
        spacing: 4
        RowLayout {
            Layout.fillWidth: true
            NText { text: "Border Size (Bordas)"; Layout.fillWidth: true }
            NText { 
                text: Math.round(pluginApi?.pluginSettings?.hyprBorder ?? 2) + "px"
                color: Color.mPrimary; font.bold: true 
            }
        }
        NValueSlider {
            Layout.fillWidth: true
            value: pluginApi?.pluginSettings?.hyprBorder ?? 2
            from: 0; to: 15
            onMoved: v => { 
                const val = Math.round(Math.max(0, Math.min(15, v)))
                pluginApi.pluginSettings.hyprBorder = val
                changed() 
            }
        }
        NText { 
            text: "Define a espessura da linha ao redor das janelas."; 
            font.pixelSize: 11; color: "#888888"; Layout.fillWidth: true 
        }
    }
}
