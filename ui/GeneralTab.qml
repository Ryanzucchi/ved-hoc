import QtQuick
import QtQuick.Layouts
import qs.Commons
import qs.Widgets

ColumnLayout {
    property var pluginApi
    signal changed()

    Layout.fillWidth: true
    spacing: 20

    NText { text: "Noctalia Interface"; font.bold: true; color: Color.mPrimary }

    // --- Arredondamento Global ---
    ColumnLayout {
        Layout.fillWidth: true
        spacing: 4
        RowLayout {
            Layout.fillWidth: true
            NText { text: "Arredondamento Global"; Layout.fillWidth: true }
            NText { 
                text: (pluginApi?.pluginSettings?.noctaliaRadius ?? 1.0).toFixed(2)
                color: Color.mPrimary; font.bold: true 
            }
        }
        NValueSlider {
            Layout.fillWidth: true
            value: pluginApi?.pluginSettings?.noctaliaRadius ?? 1.0
            from: 0.0; to: 2.0
            onMoved: v => { 
                const val = Math.max(0.0, Math.min(2.0, v))
                pluginApi.pluginSettings.noctaliaRadius = val
                changed() 
            }
        }
        NText { 
            text: "Ajusta o raio das bordas de toda a interface do Noctalia."; 
            font.pixelSize: 11; color: "#888888"; Layout.fillWidth: true 
        }
    }

    // --- Escala da UI ---
    ColumnLayout {
        Layout.fillWidth: true
        spacing: 4
        RowLayout {
            Layout.fillWidth: true
            NText { text: "Escala da UI"; Layout.fillWidth: true }
            NText { 
                text: (pluginApi?.pluginSettings?.uiScale ?? 1.0).toFixed(2) + "x"
                color: Color.mPrimary; font.bold: true 
            }
        }
        NValueSlider {
            Layout.fillWidth: true
            value: pluginApi?.pluginSettings?.uiScale ?? 1.0
            from: 0.5; to: 1.5
            onMoved: v => { 
                const val = Math.max(0.5, Math.min(1.5, v))
                pluginApi.pluginSettings.uiScale = val
                changed() 
            }
        }
        NText { 
            text: "Altera o tamanho global de todos os elementos visuais do shell."; 
            font.pixelSize: 11; color: "#888888"; Layout.fillWidth: true 
        }
    }
}
