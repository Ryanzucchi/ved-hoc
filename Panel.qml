import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import qs.Commons
import qs.Widgets
import "ui"

Rectangle {
    id: root

    property var pluginApi: null
    property var screen: null
    property string currentTab: "Interface"
    property string pendingSyncArgs: ""

    // Componente centralizado para execução
    Process {
        id: engine
        command: ["python3", "/home/zucchi/.config/noctalia/plugins/visualfx/bridge.py", "sync", ""]
        onRunningChanged: if (!running) console.log("VisualFX: Sync Engine Finished.")
    }

    Timer {
        id: syncTimer
        interval: 220
        repeat: false
        onTriggered: {
            root.applyNoctaliaStyle()
            if (root.pluginApi) root.pluginApi.saveSettings()
            root.runEngine(root.pendingSyncArgs)
        }
    }

    width: 480
    height: 650
    radius: Style.radiusL
    color: Color.mSurface
    border.width: 1
    border.color: Color.mOutline

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 20
        spacing: 15

        // Cabeçalho
        RowLayout {
            Layout.fillWidth: true
            NIcon { icon: "magic-wand"; color: Color.mPrimary }
            NText { text: "VisualFX Pro Engine"; font.pixelSize: 22; font.weight: Font.Bold }
            Item { Layout.fillWidth: true }
            NIcon { icon: "x"; MouseArea { anchors.fill: parent; onClicked: root.parent.visible = false } }
        }

        // Barra de Abas
        RowLayout {
            Layout.fillWidth: true; spacing: 8
            Repeater {
                model: ["Interface", "Janelas", "Efeitos", "Opacidade", "Terminal", "Avançado", "Studio"]
                delegate: NButton {
                    text: modelData; Layout.fillWidth: true
                    opacity: root.currentTab === modelData ? 1.0 : 0.5
                    onClicked: root.currentTab = modelData
                }
            }
        }

        Rectangle { Layout.fillWidth: true; height: 1; color: Color.mOutline }

        // Conteúdo
        Flickable {
            Layout.fillWidth: true; Layout.fillHeight: true
            contentHeight: contentColumn.height; clip: true
            interactive: root.currentTab !== "Studio"

            ColumnLayout {
                id: contentColumn
                width: parent.width; spacing: 15

                InterfaceTab {
                    visible: root.currentTab === "Interface"
                    pluginApi: root.pluginApi
                    onChanged: root.saveAndApply()
                }

                WindowsTab {
                    visible: root.currentTab === "Janelas"
                    pluginApi: root.pluginApi
                    screen: root.screen
                    onChanged: root.saveAndApply()
                }

                EffectsTab {
                    visible: root.currentTab === "Efeitos"
                    pluginApi: root.pluginApi
                    onChanged: root.saveAndApply()
                    onApplyShader: name => root.saveAndApply()
                }

                OpacityTab {
                    visible: root.currentTab === "Opacidade"
                    pluginApi: root.pluginApi
                    onChanged: root.saveAndApply()
                    onApplyPreset: (active, inactive, blur, enabled) => root.applyPreset(active, inactive, blur, enabled)
                }

                TerminalTab {
                    visible: root.currentTab === "Terminal"
                    pluginApi: root.pluginApi
                    screen: root.screen
                    onChanged: root.saveAndApply()
                }

                AdvancedTab {
                    visible: root.currentTab === "Avançado"
                    pluginApi: root.pluginApi
                    onChanged: root.saveAndApply()
                    onForceSync: root.saveAndApply(true)
                }

                StudioTab {
                    visible: root.currentTab === "Studio"
                    pluginApi: root.pluginApi
                    onChanged: root.saveAndApply()
                }
            }
        }

        NButton { Layout.fillWidth: true; text: "Force Engine Sync"; onClicked: saveAndApply(true) }
    }

    function applyPreset(active, inactive, blur, enabled) {
        if (!pluginApi) return
        pluginApi.pluginSettings.hyprActiveOpacity = active
        pluginApi.pluginSettings.hyprInactiveOpacity = inactive
        pluginApi.pluginSettings.hyprBlurSize = blur
        pluginApi.pluginSettings.hyprBlurEnabled = enabled
        saveAndApply()
    }

    function applyNoctaliaStyle() {
        if (!pluginApi || typeof Style === "undefined") return
        
        const s = pluginApi.pluginSettings
        const radiusBase = s.noctaliaRadius ?? 1.0
        const scaleBase = s.uiScale ?? 1.0
        
        // Injeção via Settings (O caminho oficial do Noctalia)
        if (typeof Settings !== "undefined" && Settings.data && Settings.data.general) {
            Settings.data.general.radiusRatio = radiusBase
            Settings.data.general.iRadiusRatio = radiusBase
            Settings.data.general.boxRadiusRatio = radiusBase
            Settings.data.general.screenRadiusRatio = radiusBase
            Settings.data.general.scaleRatio = scaleBase
            
            console.log("VisualFX: Settings.data.general ratios atualizados (Radius: " + radiusBase + ", Scale: " + scaleBase + ")")
        }
    }

    function saveAndApply(forceNow) {
        if (!pluginApi) return
        
        const s = pluginApi.pluginSettings
        
        const args = [
            "hyprRounding=" + (s.hyprRounding ?? 5),
            "hyprActiveOpacity=" + (s.hyprActiveOpacity ?? 1.0),
            "hyprInactiveOpacity=" + (s.hyprInactiveOpacity ?? 1.0),
            "hyprFullscreenOpacity=" + (s.hyprFullscreenOpacity ?? 1.0),
            "hyprShadowRange=" + (s.hyprShadowRange ?? 4),
            "hyprBlurEnabled=" + (s.hyprBlurEnabled !== false ? "true" : "false"),
            "hyprBlurSize=" + (s.hyprBlurSize ?? 5),
            "hyprBlurPasses=" + (s.hyprBlurPasses ?? 2),
            "hyprBlurNoise=" + (s.hyprBlurNoise ?? 0.0),
            "hyprBlurVibrancy=" + (s.hyprBlurVibrancy ?? 0.16),
            "hyprBlurContrast=" + (s.hyprBlurContrast ?? 1.0),
            "hyprBlurBrightness=" + (s.hyprBlurBrightness ?? 1.0),
            "hyprBlurXray=" + (s.hyprBlurXray === true ? "true" : "false"),
            "hyprAnimationsEnabled=" + (s.hyprAnimationsEnabled !== false ? "true" : "false"),
            "hyprAnimationPreset=" + (s.hyprAnimationPreset || "balanced"),
            "hyprAnimationSpeed=" + (s.hyprAnimationSpeed ?? 1.0),
            "hyprAnimationPopin=" + (s.hyprAnimationPopin ?? 60),
            "hyprWorkspaceAnimation=" + (s.hyprWorkspaceAnimation || "slide"),
            "hyprLayerAnimation=" + (s.hyprLayerAnimation || "slide"),
            "hyprGaps=" + (s.hyprGaps ?? 5),
            "hyprBorder=" + (s.hyprBorder ?? 2),
            "hyprLayoutMode=" + (s.hyprLayoutMode || "dwindle"),
            "hyprDwindlePreserveSplit=" + (s.hyprDwindlePreserveSplit !== false ? "true" : "false"),
            "hyprDwindleSmartSplit=" + (s.hyprDwindleSmartSplit === true ? "true" : "false"),
            "hyprDwindleSmartResizing=" + (s.hyprDwindleSmartResizing !== false ? "true" : "false"),
            "hyprDwindlePseudotile=" + (s.hyprDwindlePseudotile === true ? "true" : "false"),
            "hyprMasterNewStatus=" + (s.hyprMasterNewStatus || "master"),
            "hyprMasterNewOnTop=" + (s.hyprMasterNewOnTop === true ? "true" : "false"),
            "hyprMasterMfact=" + (s.hyprMasterMfact ?? 0.55),
            "hyprRoundingPower=" + (s.hyprRoundingPower ?? 2.0),
            "hyprShadowEnabled=" + (s.hyprShadowEnabled !== false ? "true" : "false"),
            "hyprShadowRenderPower=" + (s.hyprShadowRenderPower ?? 3),
            "hyprShadowColor=" + (s.hyprShadowColor || "#1a1a1a"),
            "hyprShadowAlpha=" + (s.hyprShadowAlpha ?? 0.93),
            "hyprDimInactive=" + (s.hyprDimInactive === true ? "true" : "false"),
            "hyprDimStrength=" + (s.hyprDimStrength ?? 0.2),
            "hyprDimSpecial=" + (s.hyprDimSpecial ?? 0.2),
            "filterTerminal=" + (s.filterTerminal !== false ? "true" : "false"),
            "filterBrowser=" + (s.filterBrowser === true ? "true" : "false"),
            "filterGlobal=" + (s.filterGlobal === true ? "true" : "false"),
            "customWindowRules=" + encodeURIComponent(s.customWindowRules || ""),
            "activeTexture=" + (s.activeTexture ?? "none"),
            "shaderBackend=" + (s.shaderBackend ?? "darkwindow"),
            "shaderGlobal=" + (s.shaderGlobal === true ? "true" : "false"),
            "shaderColor=" + (s.shaderColor || "#ffffff"),
            "shaderColorMix=" + (s.shaderColorMix ?? 0.0),
            "shaderColorGlow=" + (s.shaderColorGlow ?? 0.35),
            "texIntensity=" + (s.texIntensity ?? 0.35),
            "texRelief=" + (s.texRelief ?? 1.0),
            "texFrequency=" + (s.texFrequency ?? 200.0),
            "texDirection=" + (s.texDirection ?? 0.0),
            "texSize=" + (s.texSize ?? 50.0),
            "texFineGrain=" + (s.texFineGrain ?? 0.5),
            "texSpeed=" + (s.texSpeed ?? 1.0),
            "texContrast=" + (s.texContrast ?? 1.0),
            "termColorBackground=" + (s.termColorBackground || "#000000"),
            "termColorForeground=" + (s.termColorForeground || "#ffffff")
        ].join(",")

        root.pendingSyncArgs = args
        if (forceNow === true) {
            syncTimer.stop()
            applyNoctaliaStyle()
            pluginApi.saveSettings()
            runEngine(args)
        } else {
            syncTimer.restart()
        }
    }

    function runEngine(args) {
        if (engine.running)
            engine.running = false
        engine.command = ["python3", "/home/zucchi/.config/noctalia/plugins/visualfx/bridge.py", "sync", args]
        engine.running = true
    }

    Component.onCompleted: {
        applyNoctaliaStyle()
    }
}
