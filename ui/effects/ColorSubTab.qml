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
    spacing: 15

    function toHex(c) {
        let r = Math.floor(c.r * 255).toString(16).padStart(2, '0')
        let g = Math.floor(c.g * 255).toString(16).padStart(2, '0')
        let b = Math.floor(c.b * 255).toString(16).padStart(2, '0')
        return "#" + r + g + b
    }

    NText { text: "Colorização por Shader"; font.bold: true; color: Color.mPrimary }
    
    ColumnLayout {
        Layout.fillWidth: true; spacing: 8
        NText { text: "Cor do Vidro (Shader)"; font.bold: true }
        NColorPicker {
            Layout.fillWidth: true
            screen: root.screen
            selectedColor: pluginApi?.pluginSettings?.shaderColor ?? "#ffffff"
            onColorSelected: color => {
                pluginApi.pluginSettings.shaderColor = root.toHex(color)
                root.changed()
            }
        }
    }

    NValueSlider {
        label: "Intensidade da Cor (Vitral)"; Layout.fillWidth: true
        value: pluginApi?.pluginSettings?.shaderColorMix ?? 0.0
        from: 0.0; to: 1.0; onMoved: v => { pluginApi.pluginSettings.shaderColorMix = v; root.changed() }
    }

    NValueSlider {
        label: "Luz Interna da Cor"; Layout.fillWidth: true
        value: pluginApi?.pluginSettings?.shaderColorGlow ?? 0.35
        from: 0.0; to: 1.0; onMoved: v => { pluginApi.pluginSettings.shaderColorGlow = v; root.changed() }
    }
}
