import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.Commons

Item {
  id: root

  property var pluginApi: null
  property ShellScreen screen
  property string widgetId: ""
  property string section: ""
  property int sectionWidgetIndex: -1
  property int sectionWidgetsCount: 0

  property int reloadCounter: 0

  // Garante que o widget ocupe espaço correto na barra do Noctalia
  implicitWidth: loader.item ? loader.item.implicitWidth : Style.baseWidgetSize
  implicitHeight: loader.item ? loader.item.implicitHeight : Style.baseWidgetSize
  
  Layout.preferredWidth: implicitWidth
  Layout.preferredHeight: implicitHeight

  Loader {
      id: loader
      anchors.fill: parent
      source: Qt.resolvedUrl("BarWidgetUI.qml") + "?v=" + root.reloadCounter

      onLoaded: {
        if (item) {
            item.pluginApi = root.pluginApi
            item.screen = root.screen
            item.widgetId = root.widgetId
            item.section = root.section
            item.sectionWidgetIndex = root.sectionWidgetIndex
            item.sectionWidgetsCount = root.sectionWidgetsCount
        }
      }
  }

  MouseArea {
      anchors.fill: parent
      acceptedButtons: Qt.MiddleButton | Qt.RightButton
      
      onClicked: (mouse) => {
          console.log("VISUALFX: Forçando recarregamento (hot-reload)...")
          loader.source = ""
          root.reloadCounter++
          loader.source = Qt.resolvedUrl("BarWidgetUI.qml") + "?v=" + root.reloadCounter
      }
  }
}

