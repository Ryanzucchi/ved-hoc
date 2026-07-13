import QtQuick
import QtQuick.Layouts
import QtQuick.Effects
import Quickshell.Io
import qs.Commons
import qs.Widgets

Item {
    id: root
    property var pluginApi
    signal changed()

    property string subTab: "Molduras"

    Layout.fillWidth: true
    implicitHeight: 600

    property real currentGaps: pluginApi?.pluginSettings?.hyprGaps ?? 5
    property real currentBorder: pluginApi?.pluginSettings?.hyprBorder ?? 2
    property real currentRounding: pluginApi?.pluginSettings?.hyprRounding ?? 5
    property real currentRoundingPower: pluginApi?.pluginSettings?.hyprRoundingPower ?? 2.0

    function updateSetting(key, val) {
        deferTimer.pendingKey = key
        deferTimer.pendingVal = val
        deferTimer.restart()
    }

    Timer {
        id: deferTimer
        interval: 200
        repeat: false
        property string pendingKey: ""
        property var pendingVal: null
        onTriggered: {
            if (pluginApi) {
                pluginApi.pluginSettings[pendingKey] = pendingVal
                root.changed()
            }
        }
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: 12

        // Aba Selection (Minimalist visual buttons em vez de barra padrao)
        RowLayout {
            Layout.fillWidth: true
            spacing: 8
            Repeater {
                model: ["Molduras", "Bloqueio", "Menus", "Widgets"]
                delegate: Rectangle {
                    Layout.fillWidth: true
                    height: 36
                    radius: 18
                    color: root.subTab === modelData ? Color.mPrimary : "#1e1e2e"
                    border.width: 1; border.color: root.subTab === modelData ? Color.mPrimary : "#313244"
                    
                    NText {
                        text: modelData
                        anchors.centerIn: parent
                        color: root.subTab === modelData ? "#11111b" : "#bac2de"
                        font.bold: root.subTab === modelData
                    }
                    
                    MouseArea {
                        anchors.fill: parent
                        onClicked: root.subTab = modelData
                    }
                }
            }
        }

        // Canvas Area
        Rectangle {
            Layout.fillWidth: true
            Layout.fillHeight: true
            color: "#11111b"
            radius: 12
            border.width: 1; border.color: "#313244"
            clip: true

            // Grid Background
            Grid {
                anchors.fill: parent
                rows: 25; columns: 25
                Repeater {
                    model: 625
                    Rectangle {
                        width: parent.width / 25; height: parent.height / 25
                        color: "transparent"
                        border.width: 1; border.color: "#181825"
                        opacity: 0.5
                    }
                }
            }

            // ----------------------------------------------------
            // MOLDURAS (Hyprland Windows)
            // ----------------------------------------------------
            Item {
                id: moldurasArea
                anchors.fill: parent
                visible: root.subTab === "Molduras"

                property bool isDraggingAny: false

                component OrganicHandle: Rectangle {
                    id: handleRoot
                    width: 16; height: 16; radius: 8
                    color: colorLabel
                    
                    property string colorLabel: "#ffffff"
                    property string icon: ""
                    property string tooltipText: ""
                    
                    signal dragStarted()
                    signal dragUpdated(real dx, real dy)
                    signal dragEnded()

                    scale: mouseArea.pressed || mouseArea.containsMouse ? 1.5 : 1.0
                    Behavior on scale { SpringAnimation { spring: 4; damping: 0.4 } }
                    
                    Rectangle {
                        color: "#181825"; border.width: 1; border.color: handleRoot.colorLabel; radius: 6
                        width: tooltipText === "" ? 0 : tooltipLabel.width + 12; height: tooltipText === "" ? 0 : 24
                        anchors.bottom: parent.top; anchors.horizontalCenter: parent.horizontalCenter; anchors.margins: 4
                        visible: (mouseArea.pressed || mouseArea.containsMouse) && tooltipText !== ""
                        opacity: visible ? 1 : 0
                        Behavior on opacity { NumberAnimation { duration: 150 } }
                        Text { id: tooltipLabel; text: handleRoot.tooltipText; color: handleRoot.colorLabel; anchors.centerIn: parent; font.pixelSize: 11; font.bold: true }
                    }

                    MouseArea {
                        id: mouseArea
                        anchors.fill: parent
                        hoverEnabled: true
                        property real startX: 0
                        property real startY: 0

                        onPressed: (mouse) => {
                            let pt = mapToItem(parent, mouse.x, mouse.y)
                            startX = pt.x
                            startY = pt.y
                            handleRoot.dragStarted()
                        }
                        onPositionChanged: (mouse) => {
                            if (pressed) {
                                let pt = mapToItem(parent, mouse.x, mouse.y)
                                handleRoot.dragUpdated(pt.x - startX, pt.y - startY)
                            }
                        }
                        onReleased: handleRoot.dragEnded()
                        onCanceled: handleRoot.dragEnded()
                    }
                }

                component CurveHandle: Item {
                    id: curveRoot
                    width: 0; height: 0 // Anchored precisely at the corner
                    
                    property string colorLabel: "#ffffff"
                    property string tooltipText: ""
                    property int quadrant: 1 // 1: TL, 2: TR, 3: BR, 4: BL
                    property real cornerCurve: 1.0
                    
                    signal dragStarted()
                    signal dragEnded()

                    property real trackRadius: 60
                    
                    property real startAngle: quadrant === 1 ? Math.PI : (quadrant === 2 ? 1.5 * Math.PI : (quadrant === 3 ? 0 : 0.5 * Math.PI))
                    property real endAngle: startAngle + 0.5 * Math.PI
                    
                    property real progress: cornerCurve / 10.0
                    property real currentAngle: (quadrant === 2 || quadrant === 3) 
                        ? startAngle + progress * (0.5 * Math.PI)
                        : endAngle - progress * (0.5 * Math.PI)
                        
                    property real arcCenterX: quadrant === 1 || quadrant === 4 ? trackRadius : -trackRadius
                    property real arcCenterY: quadrant === 1 || quadrant === 2 ? trackRadius : -trackRadius
                    
                    onCornerCurveChanged: canvas.requestPaint()
                    Component.onCompleted: canvas.requestPaint()
                    
                    function getRForK(k_int, a) {
                        let R = trackRadius;
                        if (k_int <= 0) {
                            if (Math.abs(a - startAngle) < Math.abs(a - endAngle)) {
                                return R / Math.cos(a - startAngle);
                            } else {
                                return R / Math.cos(a - endAngle);
                            }
                        } else {
                            let stepSize = (endAngle - startAngle) / k_int;
                            let p_segment = (a - startAngle) / stepSize;
                            let i = Math.floor(p_segment);
                            if (i < 0) i = 0;
                            if (i >= k_int) i = k_int - 1;
                            
                            let a_i = startAngle + i * stepSize;
                            let a_next = startAngle + (i + 1) * stepSize;
                            let a_mid = (a_i + a_next) / 2;
                            
                            let d = R * Math.cos(stepSize / 2);
                            return d / Math.cos(a - a_mid);
                        }
                    }
                    
                    property real thumbR: {
                        let k_float = cornerCurve;
                        let k_low = Math.floor(k_float);
                        let k_high = k_low + 1;
                        let t = k_float - k_low;
                        let r_low = getRForK(k_low, currentAngle);
                        let r_high = getRForK(k_high, currentAngle);
                        return r_low * (1 - t) + r_high * t;
                    }
                    
                    Canvas {
                        id: canvas
                        x: curveRoot.arcCenterX - trackRadius - 30
                        y: curveRoot.arcCenterY - trackRadius - 30
                        width: trackRadius * 2 + 60
                        height: trackRadius * 2 + 60
                        opacity: mouseArea.pressed ? 1.0 : 0.0
                        Behavior on opacity { NumberAnimation { duration: 150 } }
                        
                        onPaint: {
                            var ctx = getContext("2d");
                            ctx.clearRect(0, 0, width, height);
                            ctx.lineWidth = 4;
                            ctx.lineCap = "round";
                            ctx.lineJoin = "round";
                            
                            var k = Math.floor(curveRoot.cornerCurve);
                            var R = curveRoot.trackRadius;
                            var cx = R + 30;
                            var cy = R + 30;
                            
                            var pStartX = cx + R * Math.cos(curveRoot.startAngle);
                            var pStartY = cy + R * Math.sin(curveRoot.startAngle);
                            var pEndX = cx + R * Math.cos(curveRoot.endAngle);
                            var pEndY = cy + R * Math.sin(curveRoot.endAngle);
                            
                            var tail = 25;
                            var ts_dx = tail * Math.cos(curveRoot.endAngle - Math.PI);
                            var ts_dy = tail * Math.sin(curveRoot.endAngle - Math.PI);
                            var te_dx = tail * Math.cos(curveRoot.startAngle - Math.PI);
                            var te_dy = tail * Math.sin(curveRoot.startAngle - Math.PI);
                            
                            // Draw the tails so the "3-sided" bevel aesthetic is completed
                            ctx.strokeStyle = curveRoot.colorLabel;
                            ctx.globalAlpha = 1.0;
                            ctx.beginPath();
                            ctx.moveTo(pStartX + ts_dx, pStartY + ts_dy);
                            ctx.lineTo(pStartX, pStartY);
                            ctx.moveTo(pEndX, pEndY);
                            ctx.lineTo(pEndX + te_dx, pEndY + te_dy);
                            ctx.stroke();
                            
                            // Draw the solid polygonal segments smoothly morphing (the active track)
                            ctx.globalAlpha = 1.0;
                            ctx.beginPath();
                            
                            var t = curveRoot.cornerCurve - Math.floor(curveRoot.cornerCurve);
                            var k_low = Math.floor(curveRoot.cornerCurve);
                            var k_high = k_low + 1;
                            
                            var steps = 40;
                            var drawStep = (curveRoot.endAngle - curveRoot.startAngle) / steps;
                            for (var i = 0; i <= steps; i++) {
                                var a = curveRoot.startAngle + i * drawStep;
                                var r_low = curveRoot.getRForK(k_low, a);
                                var r_high = curveRoot.getRForK(k_high, a);
                                var r = r_low * (1 - t) + r_high * t;
                                var px = cx + r * Math.cos(a);
                                var py = cy + r * Math.sin(a);
                                if (i === 0) ctx.moveTo(px, py);
                                else ctx.lineTo(px, py);
                            }
                            
                            ctx.stroke();
                        }
                    }
                    
                    // Thumb (Dot)
                    Rectangle {
                        id: thumb
                        width: 16; height: 16; radius: 8
                        color: curveRoot.colorLabel
                        x: arcCenterX + thumbR * Math.cos(currentAngle) - width/2
                        y: arcCenterY + thumbR * Math.sin(currentAngle) - height/2
                        
                        scale: mouseArea.pressed || mouseArea.containsMouse ? 1.5 : 1.0
                        Behavior on scale { SpringAnimation { spring: 4; damping: 0.4 } }
                        
                        Rectangle {
                            color: "#181825"; border.width: 1; border.color: curveRoot.colorLabel; radius: 6
                            width: tooltipText === "" ? 0 : tooltipLabel.width + 12; height: tooltipText === "" ? 0 : 24
                            anchors.bottom: parent.top; anchors.horizontalCenter: parent.horizontalCenter; anchors.margins: 4
                            visible: (mouseArea.pressed || mouseArea.containsMouse) && tooltipText !== ""
                            opacity: visible ? 1 : 0
                            Behavior on opacity { NumberAnimation { duration: 150 } }
                            Text { id: tooltipLabel; text: "Curva: " + Math.floor(curveRoot.cornerCurve); color: curveRoot.colorLabel; anchors.centerIn: parent; font.pixelSize: 11; font.bold: true }
                        }
                        
                        MouseArea {
                            id: mouseArea
                            anchors.fill: parent
                            anchors.margins: -10 // comfortable hit area just for the thumb
                            hoverEnabled: true
                            
                            onPressed: curveRoot.dragStarted()
                            onPositionChanged: {
                                if (pressed) {
                                    let pt = mapToItem(curveRoot, mouseX, mouseY)
                                    let relX = pt.x - arcCenterX
                                    let relY = pt.y - arcCenterY
                                    
                                    if (Math.abs(relX) < 5 && Math.abs(relY) < 5) return;
                                    
                                    let angle = Math.atan2(relY, relX)
                                    if (angle < 0) angle += 2 * Math.PI
                                    
                                    let deltaAngle = angle - startAngle
                                    
                                    if (deltaAngle > Math.PI) deltaAngle -= 2 * Math.PI
                                    if (deltaAngle < -Math.PI) deltaAngle += 2 * Math.PI
                                    
                                    if (deltaAngle < 0) deltaAngle = 0
                                    if (deltaAngle > 0.5 * Math.PI) deltaAngle = 0.5 * Math.PI
                                    
                                    let p = 0
                                    if (quadrant === 2 || quadrant === 3) {
                                        p = deltaAngle / (0.5 * Math.PI)
                                    } else {
                                        p = (0.5 * Math.PI - deltaAngle) / (0.5 * Math.PI)
                                    }
                                    
                                    let raw_val = 0.0 + p * 10.0
                                    let val = Math.round(raw_val)
                                    curveRoot.cornerCurve = Math.max(0, Math.min(10, val))
                                }
                            }
                            onReleased: curveRoot.dragEnded()
                            onCanceled: curveRoot.dragEnded()
                        }
                    }
                }

                // Gaps Preview
                Rectangle {
                    id: gapsPreview
                    property real targetGaps: root.currentGaps
                    property real displayedGaps: targetGaps
                    Behavior on displayedGaps { SpringAnimation { spring: 3; damping: 0.35 } }

                    width: mockWindow.width + (displayedGaps * 4)
                    height: mockWindow.height + (displayedGaps * 4)
                    anchors.centerIn: mockWindow
                    color: "transparent"
                    border.color: "#f38ba8"
                    border.width: 2
                    opacity: 0.8
                    radius: mockWindow.displayedRadius + displayedGaps
                    
                    OrganicHandle {
                        anchors.right: parent.right; anchors.top: parent.top; anchors.margins: -14
                        colorLabel: "#f38ba8"; icon: "⤡"
                        tooltipText: "Gaps: " + Math.round(gapsPreview.targetGaps)
                        onDragStarted: moldurasArea.isDraggingAny = true
                        onDragEnded: {
                            moldurasArea.isDraggingAny = false
                            root.updateSetting('hyprGaps', Math.round(gapsPreview.targetGaps))
                        }
                        onDragUpdated: (dx, dy) => {
                            let delta = (dx - dy) / 2
                            gapsPreview.targetGaps = Math.max(0, Math.min(40, gapsPreview.targetGaps + delta))
                        }
                    }
                }

                // Mock Window Centered
                Rectangle {
                    id: mockWindow
                    width: 480; height: 270
                    anchors.centerIn: parent
                    color: "#181825"
                    border.color: Color.mPrimary

                    property real targetScale: moldurasArea.isDraggingAny ? 0.97 : 1.0
                    property real targetBorderWidth: root.currentBorder
                    property real targetRadius: root.currentRounding
                    
                    property real displayedScale: targetScale + idleBreathing.offset
                    property real displayedBorderWidth: targetBorderWidth
                    property real displayedRadius: targetRadius

                    Behavior on displayedScale { SpringAnimation { spring: moldurasArea.isDraggingAny ? 3 : 5; damping: moldurasArea.isDraggingAny ? 0.4 : 0.25 } }
                    Behavior on displayedBorderWidth { SpringAnimation { spring: 3; damping: 0.35 } }
                    Behavior on displayedRadius { SpringAnimation { spring: 3; damping: 0.35 } }

                    scale: displayedScale
                    border.width: displayedBorderWidth
                    radius: displayedRadius

                    QtObject {
                        id: idleBreathing
                        property real offset: 0.0
                        SequentialAnimation on offset {
                            loops: Animation.Infinite
                            running: !moldurasArea.isDraggingAny
                            NumberAnimation { to: 0.004; duration: 1800; easing.type: Easing.InOutSine }
                            NumberAnimation { to: 0.0; duration: 1800; easing.type: Easing.InOutSine }
                        }
                    }

                    // Wallpaper Inside Preview
                    Image {
                        id: wallpaperImg
                        anchors.fill: parent
                        fillMode: Image.PreserveAspectFit
                        opacity: 0.8
                        asynchronous: true
                        visible: false

                        property string basePath: ""
                        property int attempt: 0
                        
                        source: basePath !== "" ? "file://" + basePath + "/preview.gif" : "file:///home/zucchi/.config/ml4w/wallpapers/wallpaper.jpg"

                        onStatusChanged: {
                            if (status === Image.Error && basePath !== "") {
                                attempt++;
                                if (attempt === 1) source = "file://" + basePath + "/preview.jpg";
                                else if (attempt === 2) source = "file://" + basePath + "/preview.png";
                                else if (attempt === 3) source = "file:///home/zucchi/.config/ml4w/wallpapers/wallpaper.jpg";
                            }
                        }

                        Process {
                            id: configReader
                            stdout: StdioCollector {}
                            onExited: (code) => {
                                if (code === 0) {
                                    var p = stdout.text.trim()
                                    if (p && p !== "null") {
                                        wallpaperImg.basePath = p
                                    }
                                }
                            }
                        }

                        Component.onCompleted: {
                            configReader.exec({ command: ["bash", "-c", "jq -r '.screens[\"DP-3\"].path' ~/.config/noctalia/plugins/linux-wallpaperengine-controller/settings.json 2>/dev/null"] })
                        }
                    }

                    Rectangle {
                        id: maskRect
                        anchors.fill: wallpaperImg
                        radius: mockWindow.displayedRadius
                        color: "white"
                        visible: false
                        layer.enabled: true
                    }

                    MultiEffect {
                        anchors.fill: wallpaperImg
                        source: wallpaperImg
                        maskEnabled: true
                        maskSource: maskRect
                    }


                    // Handles de Borda
                    OrganicHandle { // Top
                        width: 32; height: 6; radius: 3
                        property real offset: mockWindow.displayedBorderWidth
                        x: (mockWindow.width - width) / 2; y: offset - height/2
                        
                        colorLabel: Color.mPrimary
                        tooltipText: "Borda: " + Math.round(mockWindow.targetBorderWidth)
                        property real startVal: 0
                        onDragStarted: { startVal = mockWindow.targetBorderWidth; moldurasArea.isDraggingAny = true }
                        onDragEnded: { moldurasArea.isDraggingAny = false; root.updateSetting('hyprBorder', Math.round(mockWindow.targetBorderWidth)) }
                        onDragUpdated: (dx, dy) => mockWindow.targetBorderWidth = Math.max(0, Math.min(15, startVal + dy))
                    }
                    OrganicHandle { // Bottom
                        width: 32; height: 6; radius: 3
                        property real offset: mockWindow.displayedBorderWidth
                        x: (mockWindow.width - width) / 2; y: mockWindow.height - offset - height/2
                        
                        colorLabel: Color.mPrimary
                        tooltipText: "Borda: " + Math.round(mockWindow.targetBorderWidth)
                        property real startVal: 0
                        onDragStarted: { startVal = mockWindow.targetBorderWidth; moldurasArea.isDraggingAny = true }
                        onDragEnded: { moldurasArea.isDraggingAny = false; root.updateSetting('hyprBorder', Math.round(mockWindow.targetBorderWidth)) }
                        onDragUpdated: (dx, dy) => mockWindow.targetBorderWidth = Math.max(0, Math.min(15, startVal - dy))
                    }
                    OrganicHandle { // Left
                        width: 6; height: 32; radius: 3
                        property real offset: mockWindow.displayedBorderWidth
                        x: offset - width/2; y: (mockWindow.height - height) / 2
                        
                        colorLabel: Color.mPrimary
                        tooltipText: "Borda: " + Math.round(mockWindow.targetBorderWidth)
                        property real startVal: 0
                        onDragStarted: { startVal = mockWindow.targetBorderWidth; moldurasArea.isDraggingAny = true }
                        onDragEnded: { moldurasArea.isDraggingAny = false; root.updateSetting('hyprBorder', Math.round(mockWindow.targetBorderWidth)) }
                        onDragUpdated: (dx, dy) => mockWindow.targetBorderWidth = Math.max(0, Math.min(15, startVal + dx))
                    }
                    OrganicHandle { // Right
                        width: 6; height: 32; radius: 3
                        property real offset: mockWindow.displayedBorderWidth
                        x: mockWindow.width - offset - width/2; y: (mockWindow.height - height) / 2
                        
                        colorLabel: Color.mPrimary
                        tooltipText: "Borda: " + Math.round(mockWindow.targetBorderWidth)
                        property real startVal: 0
                        onDragStarted: { startVal = mockWindow.targetBorderWidth; moldurasArea.isDraggingAny = true }
                        onDragEnded: { moldurasArea.isDraggingAny = false; root.updateSetting('hyprBorder', Math.round(mockWindow.targetBorderWidth)) }
                        onDragUpdated: (dx, dy) => mockWindow.targetBorderWidth = Math.max(0, Math.min(15, startVal - dx))
                    }

                    // ==========================================
                    // RAIO (Raio interno - dentro do preview)
                    // ==========================================
                    OrganicHandle { // Top-Left Radius
                        property real offset: (1 - (mockWindow.displayedRadius / 30)) * 40
                        x: 4 + offset; y: 4 + offset
                        
                        colorLabel: "#a6e3a1"; icon: "↘"
                        tooltipText: "Raio: " + Math.round(mockWindow.targetRadius)
                        property real startVal: 0
                        onDragStarted: { startVal = mockWindow.targetRadius; moldurasArea.isDraggingAny = true }
                        onDragEnded: { moldurasArea.isDraggingAny = false; root.updateSetting('hyprRounding', Math.round(mockWindow.targetRadius)) }
                        onDragUpdated: (dx, dy) => mockWindow.targetRadius = Math.max(0, Math.min(30, startVal - (dx + dy) / 2))
                    }
                    OrganicHandle { // Top-Right Radius
                        property real offset: (1 - (mockWindow.displayedRadius / 30)) * 40
                        x: mockWindow.width - width - 4 - offset; y: 4 + offset
                        
                        colorLabel: "#a6e3a1"; icon: "↙"
                        tooltipText: "Raio: " + Math.round(mockWindow.targetRadius)
                        property real startVal: 0
                        onDragStarted: { startVal = mockWindow.targetRadius; moldurasArea.isDraggingAny = true }
                        onDragEnded: { moldurasArea.isDraggingAny = false; root.updateSetting('hyprRounding', Math.round(mockWindow.targetRadius)) }
                        onDragUpdated: (dx, dy) => mockWindow.targetRadius = Math.max(0, Math.min(30, startVal + (dx - dy) / 2))
                    }
                    OrganicHandle { // Bottom-Right Radius
                        property real offset: (1 - (mockWindow.displayedRadius / 30)) * 40
                        x: mockWindow.width - width - 4 - offset; y: mockWindow.height - height - 4 - offset
                        
                        colorLabel: "#a6e3a1"; icon: "↖"
                        tooltipText: "Raio: " + Math.round(mockWindow.targetRadius)
                        property real startVal: 0
                        onDragStarted: { startVal = mockWindow.targetRadius; moldurasArea.isDraggingAny = true }
                        onDragEnded: { moldurasArea.isDraggingAny = false; root.updateSetting('hyprRounding', Math.round(mockWindow.targetRadius)) }
                        onDragUpdated: (dx, dy) => mockWindow.targetRadius = Math.max(0, Math.min(30, startVal + (dx + dy) / 2))
                    }
                    OrganicHandle { // Bottom-Left Radius
                        property real offset: (1 - (mockWindow.displayedRadius / 30)) * 40
                        x: 4 + offset; y: mockWindow.height - height - 4 - offset
                        
                        colorLabel: "#a6e3a1"; icon: "↗"
                        tooltipText: "Raio: " + Math.round(mockWindow.targetRadius)
                        property real startVal: 0
                        onDragStarted: { startVal = mockWindow.targetRadius; moldurasArea.isDraggingAny = true }
                        onDragEnded: { moldurasArea.isDraggingAny = false; root.updateSetting('hyprRounding', Math.round(mockWindow.targetRadius)) }
                        onDragUpdated: (dx, dy) => mockWindow.targetRadius = Math.max(0, Math.min(30, startVal + (-dx + dy) / 2))
                    }

                    // ==========================================
                    // CURVA (Curvatura tangencial - arco como borda)
                    // ==========================================
                    CurveHandle { // Top-Left Curve
                        anchors.left: parent.left; anchors.top: parent.top; anchors.margins: -62
                        colorLabel: "#f9e2af"
                        quadrant: 1
                        cornerCurve: root.currentRoundingPower
                        tooltipText: "Curva: " + cornerCurve.toFixed(1)
                        onDragStarted: moldurasArea.isDraggingAny = true
                        onDragEnded: { 
                            moldurasArea.isDraggingAny = false
                            root.updateSetting('hyprRoundingPower', Math.round(cornerCurve * 10) / 10)
                        }
                    }
                    CurveHandle { // Top-Right Curve
                        anchors.right: parent.right; anchors.top: parent.top; anchors.margins: -62
                        colorLabel: "#f9e2af"
                        quadrant: 2
                        cornerCurve: root.currentRoundingPower
                        tooltipText: "Curva: " + cornerCurve.toFixed(1)
                        onDragStarted: moldurasArea.isDraggingAny = true
                        onDragEnded: { 
                            moldurasArea.isDraggingAny = false
                            root.updateSetting('hyprRoundingPower', Math.round(cornerCurve * 10) / 10)
                        }
                    }
                    CurveHandle { // Bottom-Right Curve
                        anchors.right: parent.right; anchors.bottom: parent.bottom; anchors.margins: -62
                        colorLabel: "#f9e2af"
                        quadrant: 3
                        cornerCurve: root.currentRoundingPower
                        tooltipText: "Curva: " + cornerCurve.toFixed(1)
                        onDragStarted: moldurasArea.isDraggingAny = true
                        onDragEnded: { 
                            moldurasArea.isDraggingAny = false
                            root.updateSetting('hyprRoundingPower', Math.round(cornerCurve * 10) / 10)
                        }
                    }
                    CurveHandle { // Bottom-Left Curve
                        anchors.left: parent.left; anchors.bottom: parent.bottom; anchors.margins: -62
                        colorLabel: "#f9e2af"
                        quadrant: 4
                        cornerCurve: root.currentRoundingPower
                        tooltipText: "Curva: " + cornerCurve.toFixed(1)
                        onDragStarted: moldurasArea.isDraggingAny = true
                        onDragEnded: { 
                            moldurasArea.isDraggingAny = false
                            root.updateSetting('hyprRoundingPower', Math.round(cornerCurve * 10) / 10)
                        }
                    }
                }
            }

            // ----------------------------------------------------
            // BLOQUEIO (Lock Screen)
            // ----------------------------------------------------
            Item {
                anchors.fill: parent
                visible: root.subTab === "Bloqueio"

                Rectangle {
                    width: 100; height: 30
                    x: parent.width/2 - 50; y: 40
                    color: "transparent"
                    NText { text: "12:45"; font.pixelSize: 24; font.bold: true; anchors.centerIn: parent }
                    MouseArea { anchors.fill: parent; drag.target: parent }
                }

                Rectangle {
                    width: 140; height: 40
                    x: parent.width/2 - 70; y: 120
                    color: "#292e42"
                    radius: 8
                    border.width: 1; border.color: "#3b4261"
                    NText { text: "Senha..."; anchors.centerIn: parent; color: "#a9b1d6" }
                    MouseArea { anchors.fill: parent; drag.target: parent }
                }
            }

            // ----------------------------------------------------
            // MENUS
            // ----------------------------------------------------
            Item {
                anchors.fill: parent
                visible: root.subTab === "Menus"

                Rectangle {
                    width: 160; height: 180
                    x: parent.width/2 - 80; y: parent.height/2 - 90
                    color: "#1f2335"
                    radius: 16
                    border.width: 1; border.color: "#3b4261"

                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: 16
                        spacing: 8
                        Repeater {
                            model: 4
                            Rectangle { Layout.fillWidth: true; height: 28; radius: 6; color: index === 0 ? Color.mPrimary : "#292e42" }
                        }
                    }
                    MouseArea { anchors.fill: parent; drag.target: parent }
                }
            }

            // ----------------------------------------------------
            // WIDGETS
            // ----------------------------------------------------
            Item {
                anchors.fill: parent
                visible: root.subTab === "Widgets"

                Rectangle {
                    width: 80; height: 80
                    x: parent.width/2 - 100; y: parent.height/2 - 40
                    radius: 20
                    color: Color.mSecondary
                    opacity: 0.8
                    MouseArea { anchors.fill: parent; drag.target: parent }
                }
                
                Rectangle {
                    width: 120; height: 40
                    x: parent.width/2 + 10; y: parent.height/2 - 20
                    radius: 8
                    color: "#292e42"
                    NText { text: "Texto Widget"; anchors.centerIn: parent }
                    MouseArea { anchors.fill: parent; drag.target: parent }
                }
            }
        }
    }
}
