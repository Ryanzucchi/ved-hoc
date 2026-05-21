import QtQuick
import QtQuick.Layouts
import qs.Commons
import qs.Widgets

RowLayout {
    signal apply(real active, real inactive, real blur, bool enabled)
    Layout.fillWidth: true
    spacing: 10

    NButton { 
        text: "Glass"; Layout.fillWidth: true; 
        onClicked: apply(0.8, 0.9, 15, true)
    }
    NButton { 
        text: "Ghost"; Layout.fillWidth: true; 
        onClicked: apply(0.6, 0.7, 10, true) 
    }
    NButton { 
        text: "Solid"; Layout.fillWidth: true; 
        onClicked: apply(1.0, 1.0, 0, false) 
    }
}
