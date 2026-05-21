import QtQuick
import QtQuick.Layouts
import qs.Commons
import qs.Widgets
import "transparency"

ColumnLayout {
    id: root
    property var pluginApi
    signal changed()
    signal applyPreset(real active, real inactive, real blur, bool enabled)

    property string subTab: "Aplicações"

    Layout.fillWidth: true
    spacing: 15

    RowLayout {
        Layout.fillWidth: true; spacing: 4
        Repeater {
            model: ["Aplicações", "Níveis", "Presets", "Texturas"]
            delegate: NButton {
                text: modelData; Layout.fillWidth: true
                opacity: root.subTab === modelData ? 1.0 : 0.5
                onClicked: root.subTab = modelData
            }
        }
    }

    Rectangle { Layout.fillWidth: true; height: 1; color: "#22333333" }

    Applications {
        visible: root.subTab === "Aplicações"
        pluginApi: root.pluginApi
        onChanged: root.changed()
    }

    Levels {
        visible: root.subTab === "Níveis"
        pluginApi: root.pluginApi
        onChanged: root.changed()
    }

    Presets {
        visible: root.subTab === "Presets"
        onApply: (active, inactive, blur, enabled) => root.applyPreset(active, inactive, blur, enabled)
    }

    Textures {
        visible: root.subTab === "Texturas"
        pluginApi: root.pluginApi
        onChanged: root.changed()
    }
}
