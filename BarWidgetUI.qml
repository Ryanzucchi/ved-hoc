import QtQuick
import Quickshell
import qs.Commons
import qs.Widgets

NIconButton {
  id: root

  property var pluginApi: null
  property ShellScreen screen
  property string widgetId: ""
  property string section: ""
  property int sectionWidgetIndex: -1
  property int sectionWidgetsCount: 0

  readonly property string screenName: screen?.name ?? ""
  readonly property real capsuleHeight: Style.getCapsuleHeightForScreen(screenName)

  baseSize: capsuleHeight
  applyUiScale: false
  customRadius: Style.radiusL
  icon: "package" 
  
  // Efeito Rainbow integrado no ícone
  readonly property real rotationSpeed: pluginApi?.pluginSettings?.rotationSpeed ?? 1.0
  readonly property bool useRainbow: pluginApi?.pluginSettings?.useRainbow ?? true

  PropertyAnimation {
    id: hueAnim
    target: hueAnim
    property: "value"
    from: 0; to: 1
    duration: 4000 / root.rotationSpeed
    loops: Animation.Infinite
    running: root.useRainbow
    property real value: 0
  }

  // Cor do ícone animada
  colorFg: root.useRainbow ? Qt.hsla(hueAnim.value, 0.8, 0.7, 1.0) : Color.mOnSurface
  colorFgHover: root.useRainbow ? Qt.hsla((hueAnim.value + 0.1) % 1.0, 0.9, 0.8, 1.0) : Color.mOnHover

  // Cores de fundo e borda padrão do Noctalia
  colorBg: Style.capsuleColor
  colorBgHover: Color.mHover
  colorBorder: Style.capsuleBorderColor
  colorBorderHover: Style.capsuleBorderColor

  onClicked: {
    if (pluginApi) {
        if (typeof pluginApi.openPanel === "function") {
            pluginApi.openPanel(root.screen)
        } else {
            pluginApi.openSettings(root.screen)
        }
    }
  }

  // Permite que o right/middle click vaze para o Loader no BarWidget.qml para o Hot-Reload
  onRightClicked: mouse => { mouse.accepted = false }
}
