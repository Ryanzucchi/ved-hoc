import QtQuick
import QtQuick.Layouts
import qs.Commons
import qs.Modules.DesktopWidgets
import qs.Widgets

DraggableDesktopWidget {
    id: root

    property var pluginApi: null

    implicitWidth: 300
    implicitHeight: 180

    width: implicitWidth
    height: implicitHeight

    Rectangle {
        anchors.fill: parent

        radius: Style.radiusL

        color: Color.mSurface

        border.width: 1
        border.color: Color.mOutline

        ColumnLayout {
            anchors.centerIn: parent

            spacing: 12

            NText {
                text: "VISUALFX"
                color: "white"
                pointSize: 24
            }

            NText {
                text: "Plugin Loaded"
                color: "#dddddd"
                pointSize: 14
            }
        }
    }

    Component.onCompleted: {
        console.log("VISUALFX INSTANCE CREATED")
    }
}	
