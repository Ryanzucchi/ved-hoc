import QtQuick
import QtQuick.Layouts
import qs.Commons
import qs.Widgets

ColumnLayout {
    id: root
    property var pluginApi
    property var screen
    signal changed()

    Layout.fillWidth: true
    spacing: 20

    function toHex(c) {
        let r = Math.floor(c.r * 255).toString(16).padStart(2, '0')
        let g = Math.floor(c.g * 255).toString(16).padStart(2, '0')
        let b = Math.floor(c.b * 255).toString(16).padStart(2, '0')
        return "#" + r + g + b
    }

    NText { text: "Customização do Terminal (Kitty)"; font.bold: true; color: Color.mPrimary }
    NText { text: "Ajuste as cores internas do terminal de forma visual."; font.pixelSize: 11; color: "#888888" }

    // --- Fundo do Terminal ---
    ColumnLayout {
        Layout.fillWidth: true; spacing: 8
        NText { text: "Cor de Fundo (Background)"; font.bold: true }
        NColorPicker {
            Layout.fillWidth: true
            screen: root.screen
            selectedColor: pluginApi?.pluginSettings?.termColorBackground ?? "#000000"
            onColorSelected: color => {
                pluginApi.pluginSettings.termColorBackground = root.toHex(color)
                root.changed()
            }
        }
    }

    // --- Texto do Terminal ---
    ColumnLayout {
        Layout.fillWidth: true; spacing: 8
        NText { text: "Cor do Texto (Foreground)"; font.bold: true }
        NColorPicker {
            Layout.fillWidth: true
            screen: root.screen
            selectedColor: pluginApi?.pluginSettings?.termColorForeground ?? "#ffffff"
            onColorSelected: color => {
                pluginApi.pluginSettings.termColorForeground = root.toHex(color)
                root.changed()
            }
        }
    }

    // --- Presets Rápidos ---
    ColumnLayout {
        Layout.fillWidth: true; spacing: 10
        NText { text: "Presets Rápidos"; font.bold: true }
        RowLayout {
            Layout.fillWidth: true; spacing: 10
            NButton {
                text: "Matrix Classic"; Layout.fillWidth: true
                onClicked: {
                    pluginApi.pluginSettings.termColorBackground = "#000000"
                    pluginApi.pluginSettings.termColorForeground = "#00ff00"
                    root.changed()
                }
            }
            NButton {
                text: "Deep Blue"; Layout.fillWidth: true
                onClicked: {
                    pluginApi.pluginSettings.termColorBackground = "#070722"
                    pluginApi.pluginSettings.termColorForeground = "#ffffff"
                    root.changed()
                }
            }
        }
    }
}
