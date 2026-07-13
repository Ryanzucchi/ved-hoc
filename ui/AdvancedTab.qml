import QtQuick
import QtQuick.Layouts
import Quickshell.Io
import qs.Commons
import qs.Widgets

ColumnLayout {
    id: root
    property var pluginApi
    signal changed()
    signal forceSync()

    property string subTab: "Layout"
    property bool confirmInstall: false
    property bool confirmRestart: false
    property string actionStatus: ""

    Layout.fillWidth: true
    spacing: 15

    Process {
        id: actionProcess
        command: ["python3", "/home/zucchi/.config/noctalia/plugins/visualfx/bridge.py", "deps"]
        onRunningChanged: {
            if (!running && root.actionStatus.length === 0)
                root.actionStatus = "Comando finalizado."
        }
    }

    RowLayout {
        Layout.fillWidth: true; spacing: 4
        Repeater {
            model: ["Animações", "Layout", "Rules", "Deps"]
            delegate: NButton {
                text: modelData; Layout.fillWidth: true
                opacity: root.subTab === modelData ? 1.0 : 0.5
                onClicked: root.subTab = modelData
            }
        }
    }

    Rectangle { Layout.fillWidth: true; height: 1; color: "#22333333" }

    function setPreset(name, speed, popin, workspace, layer) {
        pluginApi.pluginSettings.hyprAnimationPreset = name
        pluginApi.pluginSettings.hyprAnimationSpeed = speed
        pluginApi.pluginSettings.hyprAnimationPopin = popin
        pluginApi.pluginSettings.hyprWorkspaceAnimation = workspace
        pluginApi.pluginSettings.hyprLayerAnimation = layer
        root.changed()
    }

    function appendRule(rule) {
        const current = pluginApi.pluginSettings.customWindowRules || ""
        pluginApi.pluginSettings.customWindowRules = current.length > 0 ? current + "; " + rule : rule
        root.changed()
    }

    function runBridge(mode, args) {
        root.actionStatus = "Executando " + mode + "..."
        actionProcess.command = ["python3", "/home/zucchi/.config/noctalia/plugins/visualfx/bridge.py", mode, args || ""]
        actionProcess.running = true
    }

    ColumnLayout {
        visible: root.subTab === "Animações"
        Layout.fillWidth: true; spacing: 18

        NToggle {
            label: "Animations Enabled"; checked: pluginApi?.pluginSettings?.hyprAnimationsEnabled ?? true
            onToggled: v => { pluginApi.pluginSettings.hyprAnimationsEnabled = v; changed() }
        }

        ColumnLayout {
            Layout.fillWidth: true; spacing: 6
            NText { text: "Perfis de Animação"; font.bold: true; font.pixelSize: 13 }
            NText { text: "Escolha um comportamento pré-definido para as transições de janelas."; font.pixelSize: 11; color: "#888888" }
            RowLayout {
                Layout.fillWidth: true; spacing: 8
                NButton { text: "Balanced"; Layout.fillWidth: true; opacity: (pluginApi?.pluginSettings?.hyprAnimationPreset ?? "balanced") === "balanced" ? 1.0 : 0.55; onClicked: root.setPreset("balanced", 1.0, 60, "slide", "slide") }
                NButton { text: "Snappy"; Layout.fillWidth: true; opacity: pluginApi?.pluginSettings?.hyprAnimationPreset === "snappy" ? 1.0 : 0.55; onClicked: root.setPreset("snappy", 1.35, 45, "slidefade", "fade") }
                NButton { text: "Smooth"; Layout.fillWidth: true; opacity: pluginApi?.pluginSettings?.hyprAnimationPreset === "smooth" ? 1.0 : 0.55; onClicked: root.setPreset("smooth", 0.75, 70, "slide", "slide") }
            }

            RowLayout {
                Layout.fillWidth: true; spacing: 8
                NButton { text: "Minimal"; Layout.fillWidth: true; opacity: pluginApi?.pluginSettings?.hyprAnimationPreset === "minimal" ? 1.0 : 0.55; onClicked: root.setPreset("minimal", 1.8, 20, "fade", "fade") }
                NButton { text: "Expressive"; Layout.fillWidth: true; opacity: pluginApi?.pluginSettings?.hyprAnimationPreset === "expressive" ? 1.0 : 0.55; onClicked: root.setPreset("expressive", 0.85, 80, "slide", "slide") }
            }
        }

        ColumnLayout {
            Layout.fillWidth: true; spacing: 4
            RowLayout {
                Layout.fillWidth: true
                NText { text: "Animation Speed"; Layout.fillWidth: true }
                NText { text: (pluginApi?.pluginSettings?.hyprAnimationSpeed ?? 1.0).toFixed(2) + "x"; color: Color.mPrimary; font.bold: true }
            }
            NValueSlider {
                Layout.fillWidth: true; value: pluginApi?.pluginSettings?.hyprAnimationSpeed ?? 1.0; from: 0.4; to: 2.0
                onMoved: v => { pluginApi.pluginSettings.hyprAnimationSpeed = Math.max(0.4, Math.min(2.0, v)); changed() }
            }
            NText { text: "Multiplicador de velocidade global das animações."; font.pixelSize: 11; color: "#888888" }
        }

        ColumnLayout {
            Layout.fillWidth: true; spacing: 4
            RowLayout {
                Layout.fillWidth: true
                NText { text: "Window Pop-in"; Layout.fillWidth: true }
                NText { text: Math.round(pluginApi?.pluginSettings?.hyprAnimationPopin ?? 60) + "%"; color: Color.mPrimary; font.bold: true }
            }
            NValueSlider {
                Layout.fillWidth: true; value: pluginApi?.pluginSettings?.hyprAnimationPopin ?? 60; from: 0; to: 100
                onMoved: v => { pluginApi.pluginSettings.hyprAnimationPopin = Math.round(Math.max(0, Math.min(100, v))); changed() }
            }
            NText { text: "Escala inicial da janela ao abrir (0% é um ponto, 100% abre no tamanho real)."; font.pixelSize: 11; color: "#888888" }
        }

        ColumnLayout {
            Layout.fillWidth: true; spacing: 6
            NText { text: "Workspace Transitions"; font.bold: true; font.pixelSize: 13 }
            RowLayout {
                Layout.fillWidth: true; spacing: 8
                NButton { text: "Workspace Slide"; Layout.fillWidth: true; opacity: (pluginApi?.pluginSettings?.hyprWorkspaceAnimation ?? "slide") === "slide" ? 1.0 : 0.55; onClicked: { pluginApi.pluginSettings.hyprWorkspaceAnimation = "slide"; changed() } }
                NButton { text: "Workspace Fade"; Layout.fillWidth: true; opacity: pluginApi?.pluginSettings?.hyprWorkspaceAnimation === "fade" ? 1.0 : 0.55; onClicked: { pluginApi.pluginSettings.hyprWorkspaceAnimation = "fade"; changed() } }
                NButton { text: "Slide+Fade"; Layout.fillWidth: true; opacity: pluginApi?.pluginSettings?.hyprWorkspaceAnimation === "slidefade" ? 1.0 : 0.55; onClicked: { pluginApi.pluginSettings.hyprWorkspaceAnimation = "slidefade"; changed() } }
            }
            NText { text: "Define o efeito visual ao trocar de área de trabalho."; font.pixelSize: 11; color: "#888888" }
        }
    }

    ColumnLayout {
        visible: root.subTab === "Layout"
        Layout.fillWidth: true; spacing: 18

        ColumnLayout {
            Layout.fillWidth: true; spacing: 6
            NText { text: "Layout Mode"; font.bold: true; font.pixelSize: 13 }
            RowLayout {
                Layout.fillWidth: true; spacing: 8
                NButton { text: "Dwindle"; Layout.fillWidth: true; opacity: (pluginApi?.pluginSettings?.hyprLayoutMode ?? "dwindle") === "dwindle" ? 1.0 : 0.55; onClicked: { pluginApi.pluginSettings.hyprLayoutMode = "dwindle"; changed() } }
                NButton { text: "Master"; Layout.fillWidth: true; opacity: pluginApi?.pluginSettings?.hyprLayoutMode === "master" ? 1.0 : 0.55; onClicked: { pluginApi.pluginSettings.hyprLayoutMode = "master"; changed() } }
            }
            NText { text: "Dwindle: as janelas se dividem em espiral. Master: uma janela principal com pilha lateral."; font.pixelSize: 11; color: "#888888" }
        }

        ColumnLayout {
            Layout.fillWidth: true; spacing: 12
            NToggle { 
                label: "Preserve Split"; checked: pluginApi?.pluginSettings?.hyprDwindlePreserveSplit ?? true; onToggled: v => { pluginApi.pluginSettings.hyprDwindlePreserveSplit = v; changed() } 
            }
            NToggle { 
                label: "Smart Split"; checked: pluginApi?.pluginSettings?.hyprDwindleSmartSplit ?? false; onToggled: v => { pluginApi.pluginSettings.hyprDwindleSmartSplit = v; changed() } 
            }
            NToggle { 
                label: "Smart Resizing"; checked: pluginApi?.pluginSettings?.hyprDwindleSmartResizing ?? true; onToggled: v => { pluginApi.pluginSettings.hyprDwindleSmartResizing = v; changed() } 
            }
            NToggle { 
                label: "Master New On Top"; checked: pluginApi?.pluginSettings?.hyprMasterNewOnTop ?? false; onToggled: v => { pluginApi.pluginSettings.hyprMasterNewOnTop = v; changed() } 
            }
        }

        ColumnLayout {
            Layout.fillWidth: true; spacing: 4
            RowLayout {
                Layout.fillWidth: true
                NText { text: "Master Factor"; Layout.fillWidth: true }
                NText { text: (pluginApi?.pluginSettings?.hyprMasterMfact ?? 0.55).toFixed(2); color: Color.mPrimary; font.bold: true }
            }
            NValueSlider {
                Layout.fillWidth: true; value: pluginApi?.pluginSettings?.hyprMasterMfact ?? 0.55; from: 0.2; to: 0.8
                onMoved: v => { pluginApi.pluginSettings.hyprMasterMfact = Math.max(0.2, Math.min(0.8, v)); changed() }
            }
            NText { text: "Define o tamanho da janela Master em relação ao resto da tela."; font.pixelSize: 11; color: "#888888" }
        }
    }

    ColumnLayout {
        visible: root.subTab === "Rules"
        Layout.fillWidth: true; spacing: 14

        NTextInput {
            Layout.fillWidth: true
            label: "Window Rules"
            placeholderText: "opacity 0.85 0.75, class:(kitty); float, title:(Picture-in-Picture)"
            text: pluginApi?.pluginSettings?.customWindowRules ?? ""
            onTextChanged: {
                if (pluginApi) {
                    pluginApi.pluginSettings.customWindowRules = text
                    root.changed()
                }
            }
        }

        RowLayout {
            Layout.fillWidth: true; spacing: 8
            NButton { text: "Kitty Glass"; Layout.fillWidth: true; onClicked: root.appendRule("opacity 0.82 0.72, class:(kitty)") }
            NButton { text: "PiP Float"; Layout.fillWidth: true; onClicked: root.appendRule("float, title:(Picture-in-Picture)") }
            NButton { text: "No Blur Video"; Layout.fillWidth: true; onClicked: root.appendRule("noblur, class:(mpv)") }
        }

        NButton {
            Layout.fillWidth: true
            text: "Apply Rules Now"
            onClicked: root.forceSync()
        }
    }

    ColumnLayout {
        visible: root.subTab === "Deps"
        Layout.fillWidth: true; spacing: 14

        NTextInput {
            Layout.fillWidth: true
            label: "Pacotes de personalizacao"
            placeholderText: "hyprpicker jq wl-clipboard matugen swww hyprshade imagemagick"
            text: pluginApi?.pluginSettings?.dependencyPackages ?? "hyprpicker jq wl-clipboard matugen swww hyprshade imagemagick"
            onTextChanged: if (pluginApi) pluginApi.pluginSettings.dependencyPackages = text
        }

        RowLayout {
            Layout.fillWidth: true; spacing: 8
            NButton {
                text: root.confirmInstall ? "Confirm Install" : "Install Missing"
                Layout.fillWidth: true
                onClicked: {
                    if (!root.confirmInstall) {
                        root.confirmInstall = true
                        root.actionStatus = "Clique novamente para abrir o terminal com yay."
                    } else {
                        root.confirmInstall = false
                        root.runBridge("install-deps", pluginApi.pluginSettings.dependencyPackages || "")
                    }
                }
            }
            NButton {
                text: root.confirmRestart ? "Confirm Restart" : "Reload Session"
                Layout.fillWidth: true
                onClicked: {
                    if (!root.confirmRestart) {
                        root.confirmRestart = true
                        root.actionStatus = "Clique novamente para recarregar Hyprland e reiniciar o Noctalia shell."
                    } else {
                        root.confirmRestart = false
                        root.runBridge("restart-session", "")
                    }
                }
            }
        }

        NText {
            Layout.fillWidth: true
            text: root.actionStatus
            color: Color.mPrimary
            wrapMode: Text.WordWrap
        }
    }
}
