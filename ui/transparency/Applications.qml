import QtQuick
import QtQuick.Layouts
import qs.Commons
import qs.Widgets

ColumnLayout {
    property var pluginApi
    signal changed()

    Layout.fillWidth: true
    spacing: 12

    NText { text: "Permissor de Transparência"; font.bold: true }
    NText { text: "Defina quais janelas serão afetadas."; font.pixelSize: 12; color: "#aaaaaa" }
    
    NToggle {
        label: "Terminal (Kitty)"; 
        checked: pluginApi?.pluginSettings?.filterTerminal ?? true
        onToggled: v => { pluginApi.pluginSettings.filterTerminal = v; changed() }
    }
    
    NToggle {
        label: "Navegadores"; 
        checked: pluginApi?.pluginSettings?.filterBrowser ?? false
        onToggled: v => { pluginApi.pluginSettings.filterBrowser = v; changed() }
    }

    NToggle {
        label: "Global (Tudo)"; 
        checked: pluginApi?.pluginSettings?.filterGlobal ?? false
        onToggled: v => { pluginApi.pluginSettings.filterGlobal = v; changed() }
    }
}
