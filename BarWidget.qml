import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.Commons
import qs.Widgets

Rectangle {
  id: root

  // Plugin API (injected by PluginService)
  property var pluginApi: null

  // Required properties for bar widgets
  property ShellScreen screen
  property string widgetId: ""
  property string section: ""
  property int sectionWidgetIndex: -1
  property int sectionWidgetsCount: 0

  // Configurações Reativas
  readonly property real glowIntensity: pluginApi?.pluginSettings?.glowIntensity ?? 0.7
  readonly property real rotationSpeed: pluginApi?.pluginSettings?.rotationSpeed ?? 1.0
  readonly property bool useRainbow: pluginApi?.pluginSettings?.useRainbow ?? true

  implicitWidth: row.implicitWidth + Style.marginM * 2
  implicitHeight: Style.barHeight

  color: Style.capsuleColor
  radius: Style.radiusM
  border.color: Style.capsuleBorderColor
  border.width: Style.capsuleBorderWidth

  RowLayout {
    id: row
    anchors.centerIn: parent
    spacing: Style.marginS

    // Círculo animado com efeitos customizáveis
    Rectangle {
      width: 10
      height: 10
      radius: width / 2
      
      color: root.useRainbow 
        ? Qt.hsla(hueAnim.value, 0.7, 0.6, 1.0)
        : Color.mPrimary

      NumberAnimation on opacity {
        loops: Animation.Infinite
        from: 0.3 * root.glowIntensity
        to: 1.0
        duration: 2000 / root.rotationSpeed
      }

      PropertyAnimation {
        id: hueAnim
        target: hueAnim
        property: "value"
        from: 0; to: 1
        duration: 5000 / root.rotationSpeed
        loops: Animation.Infinite
        running: root.useRainbow
        
        property real value: 0
      }
    }

    NText {
      text: "VFX"
      color: Color.mOnSurface
      pointSize: Style.fontSizeS
      font.weight: Font.Bold
    }
  }

  MouseArea {
    anchors.fill: parent
    cursorShape: Qt.PointingHandCursor
    onClicked: {
      if (pluginApi) {
          // Passamos a propriedade 'screen' para que o Noctalia saiba em qual monitor abrir
          if (typeof pluginApi.openPanel === "function") {
              pluginApi.openPanel(root.screen)
          } else {
              pluginApi.openSettings(root.screen)
          }
      }
    }
  }

  Component.onCompleted: {
    console.log("VISUALFX: BarWidget customizável pronto.")
  }
}


