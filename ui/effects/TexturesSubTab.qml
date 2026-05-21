import QtQuick
import QtQuick.Layouts
import qs.Commons
import qs.Widgets

ColumnLayout {
    id: root
    property var pluginApi
    signal changed()
    signal applyShader(string name)

    Layout.fillWidth: true
    spacing: 15

    readonly property string selectedTexture: pluginApi?.pluginSettings?.activeTexture ?? "none"

    function hasFrequency(texture) {
        return ["grain", "frosted", "reeded", "grid", "waves", "prism", "ice", "brushed", "etched", "vintage", "marble", "scanlines", "carbon"].includes(texture)
    }

    function hasSize(texture) {
        return ["mosaic", "grid", "dots", "honeycomb", "rain", "brushed", "etched", "bubbles", "cracked", "vintage"].includes(texture)
    }

    function hasDirection(texture) {
        return ["reeded", "rain", "brushed", "scanlines", "carbon"].includes(texture)
    }

    function hasNoise(texture) {
        return ["grain", "frosted", "sand", "vintage", "etched", "brushed"].includes(texture)
    }

    function hasSpeed(texture) {
        return ["frosted", "waves", "prism", "rain", "vintage", "marble", "scanlines"].includes(texture)
    }

    function hasContrast(texture) {
        return ["frosted", "reeded", "mosaic", "grid", "dots", "honeycomb", "prism", "ice", "rain", "etched", "bubbles", "cracked", "sand", "carbon"].includes(texture)
    }

    NText { text: "Biblioteca de Texturas (20+)"; font.bold: true; color: Color.mPrimary }

    NToggle {
        label: "Modo Avançado (shader por janela)"
        checked: (pluginApi?.pluginSettings?.shaderBackend ?? "darkwindow") === "darkwindow"
        onToggled: v => {
            pluginApi.pluginSettings.shaderBackend = v ? "darkwindow" : "safe"
            changed()
        }
    }

    // --- SELETOR DE TEXTURA ---
    Rectangle {
        Layout.fillWidth: true
        Layout.preferredHeight: 220
        color: "#22333333"; radius: 10; border.width: 1; border.color: "#333333"

        Flickable {
            anchors.fill: parent; anchors.margins: 8; contentHeight: grid.height; clip: true
            GridLayout {
                id: grid; width: parent.width; columns: 3; columnSpacing: 8; rowSpacing: 8
                Repeater {
                    model: [
                        { id: "none", label: "Nenhum" },
                        { id: "grain", label: "Grão (Nativo)" },
                        { id: "frosted", label: "Jateado" },
                        { id: "reeded", label: "Canelado" },
                        { id: "mosaic", label: "Mosaico" },
                        { id: "grid", label: "Quadriculado" },
                        { id: "dots", label: "Pontilhado" },
                        { id: "honeycomb", label: "Hexágonos" },
                        { id: "prism", label: "Prisma" },
                        { id: "ice", label: "Gelo" },
                        { id: "rain", label: "Chuva" },
                        { id: "brushed", label: "Escovado" },
                        { id: "etched", label: "Gravado" },
                        { id: "bubbles", label: "Bolhas" },
                        { id: "cracked", label: "Rachado" },
                        { id: "waves", label: "Ondas" },
                        { id: "sand", label: "Areia" },
                        { id: "vintage", label: "Vintage" },
                        { id: "marble", label: "Mármore" },
                        { id: "scanlines", label: "Linhas TV" },
                        { id: "carbon", label: "Fibra" }
                    ]
                    delegate: NButton {
                        text: modelData.label; Layout.fillWidth: true
                        opacity: root.selectedTexture === modelData.id ? 1.0 : 0.5
                        onClicked: {
                            pluginApi.pluginSettings.activeTexture = modelData.id
                            root.applyShader(modelData.id)
                        }
                    }
                }
            }
        }
    }

    Rectangle { Layout.fillWidth: true; height: 1; color: "#333333" }

    // --- CONFIGURAÇÕES DINÂMICAS ---
    ColumnLayout {
        Layout.fillWidth: true; spacing: 12
        visible: root.selectedTexture !== "none"

        NText { 
            text: "Ajustes de " + root.selectedTexture.toUpperCase()
            font.bold: true; color: Color.mPrimary; font.pixelSize: 14 
        }

        NValueSlider {
            label: "Intensidade / Relevo"; Layout.fillWidth: true
            value: pluginApi?.pluginSettings?.texRelief ?? 1.0
            from: 0.0; to: 5.0; onMoved: v => { pluginApi.pluginSettings.texRelief = v; changed() }
        }

        NValueSlider {
            label: "Força da Textura"; Layout.fillWidth: true
            value: pluginApi?.pluginSettings?.texIntensity ?? 0.35
            from: 0.0; to: 1.0; onMoved: v => { pluginApi.pluginSettings.texIntensity = v; changed() }
        }

        // Sliders de contexto (aparecem conforme a necessidade da textura)
        ColumnLayout {
            visible: root.hasFrequency(root.selectedTexture)
            Layout.fillWidth: true
            NValueSlider {
                label: "Frequência / Escala"; Layout.fillWidth: true
                value: pluginApi?.pluginSettings?.texFrequency ?? 200.0
                from: 1.0; to: 1600.0; onMoved: v => { pluginApi.pluginSettings.texFrequency = v; changed() }
            }
        }

        ColumnLayout {
            visible: root.hasSize(root.selectedTexture)
            Layout.fillWidth: true
            NValueSlider {
                label: "Tamanho do Padrão"; Layout.fillWidth: true
                value: pluginApi?.pluginSettings?.texSize ?? 50.0
                from: 2.0; to: 240.0; onMoved: v => { pluginApi.pluginSettings.texSize = v; changed() }
            }
        }

        ColumnLayout {
            visible: root.hasDirection(root.selectedTexture)
            Layout.fillWidth: true
            NValueSlider {
                label: "Direção"; Layout.fillWidth: true
                value: pluginApi?.pluginSettings?.texDirection ?? 0.0
                from: 0.0; to: 1.0; onMoved: v => { pluginApi.pluginSettings.texDirection = v; changed() }
            }
        }

        ColumnLayout {
            visible: root.hasNoise(root.selectedTexture)
            Layout.fillWidth: true
            NValueSlider {
                label: "Granulação Fina"; Layout.fillWidth: true
                value: pluginApi?.pluginSettings?.texFineGrain ?? 0.5
                from: 0.0; to: 1.0; onMoved: v => { pluginApi.pluginSettings.texFineGrain = v; changed() }
            }
        }

        ColumnLayout {
            visible: root.hasSpeed(root.selectedTexture)
            Layout.fillWidth: true
            NValueSlider {
                label: "Velocidade da Animação"; Layout.fillWidth: true
                value: pluginApi?.pluginSettings?.texSpeed ?? 1.0
                from: 0.0; to: 5.0; onMoved: v => { pluginApi.pluginSettings.texSpeed = v; changed() }
            }
        }

        ColumnLayout {
            visible: root.hasContrast(root.selectedTexture)
            Layout.fillWidth: true
            NValueSlider {
                label: "Nitidez / Contraste"; Layout.fillWidth: true
                value: pluginApi?.pluginSettings?.texContrast ?? 1.0
                from: 0.1; to: 4.0; onMoved: v => { pluginApi.pluginSettings.texContrast = v; changed() }
            }
        }
    }
}
