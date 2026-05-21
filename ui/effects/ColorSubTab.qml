import QtQuick
import QtQuick.Layouts
import qs.Commons
import qs.Widgets

ColumnLayout {
    property var pluginApi
    signal changed()

    Layout.fillWidth: true
    spacing: 15

    NText { text: "Colorização por Shader"; font.bold: true; color: "#6750A4" }
    NText { text: "Escolha uma tonalidade para aplicar sobre o vidro das janelas."; font.pixelSize: 11; color: "#888888" }

    // Simulação de Color Picker (Grade de Cores)
    Flow {
        Layout.fillWidth: true
        spacing: 10
        Repeater {
            model: ["#ffffff", "#ff0000", "#00ff00", "#0000ff", "#ffff00", "#ff00ff", "#00ffff", "#ffa500", "#800080", "#008080"]
            delegate: Rectangle {
                width: 35; height: 35; radius: 18
                color: modelData
                border.width: pluginApi?.pluginSettings?.shaderColor === modelData ? 3 : 1
                border.color: "white"
                
                MouseArea {
                    anchors.fill: parent
                    onClicked: {
                        pluginApi.pluginSettings.shaderColor = modelData
                        changed()
                    }
                }
            }
        }
    }

    NValueSlider {
        label: "Intensidade da Cor (Vitral)"; Layout.fillWidth: true
        value: pluginApi?.pluginSettings?.shaderColorMix ?? 0.0
        from: 0.0; to: 1.0; onMoved: v => { pluginApi.pluginSettings.shaderColorMix = v; changed() }
    }

    NValueSlider {
        label: "Luz Interna da Cor"; Layout.fillWidth: true
        value: pluginApi?.pluginSettings?.shaderColorGlow ?? 0.35
        from: 0.0; to: 1.0; onMoved: v => { pluginApi.pluginSettings.shaderColorGlow = v; changed() }
    }
}
