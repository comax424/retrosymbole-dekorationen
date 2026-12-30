// SPDX-License-Identifier: GPL-2.0-or-later
// Gemeinsame Grundlage der Retro-Dekorationen: Farben, Ränder, Schatten.
import QtQuick
import org.kde.kwin.decoration

Decoration {
    id: base
    alpha: true
    default property alias content: window.data

    // vom Stil gesetzt
    property int minBar: 22
    property int barPad: 6
    property int liftNormal: 0          // Höhe über der Titelleiste
    property int gap: 0                 // Abstand Titelleiste zu Inhalt
    property int sideNormal: 5
    property int bottomNormal: 5
    property int overhang: 0            // Griff, der rechts/unten übersteht
    property Item titleItem
    property var parts: [{x: 0, y: 0, w: window.width, h: window.height, r: 0}]

    readonly property alias options: opts
    DecorationOptions { id: opts; deco: decoration }
    FontMetrics { id: metrics; font: opts.titleFont }
    SystemPalette { id: palette; colorGroup: SystemPalette.Active }

    readonly property alias win: window
    readonly property bool active: decoration.client.active
    readonly property bool maximized: decoration.client.maximized
    readonly property int barHeight: Math.max(minBar, Math.ceil(metrics.height) + barPad)
    readonly property int lift: maximized ? 0 : liftNormal
    readonly property int shadow: maximized ? 0 : 4
    readonly property int over: bottomBar > 2 ? overhang : 0
    property int sideSet: sideNormal
    property int bottomSet: bottomNormal
    readonly property int side: maximized ? 0 : sideSet
    readonly property int bottomBar: maximized ? 0 : bottomSet

    function mix(a, b, t) {
        return Qt.rgba(a.r + (b.r - a.r) * t, a.g + (b.g - a.g) * t, a.b + (b.b - a.b) * t, 1);
    }
    function tone(c) { return 0.3 * c.r + 0.59 * c.g + 0.11 * c.b; }
    function lighter(c) { return mix(c, Qt.color("white"), Math.max(0.3, Math.min(0.85, 0.42 + (tone(c) - 0.345) * 1.3))); }
    function darker(c) { return mix(c, Qt.color("black"), Math.max(0.3, Math.min(0.6, 0.55 - (tone(c) - 0.345) * 0.9))); }
    function inkOn(c) { return tone(c) < 0.5 ? Qt.color("white") : ink; }

    readonly property color ink: "#141414"
    // Titel: Licht, Grundton, Schatten. In dunklen Schemata wird inaktiv etwas dunkler.
    readonly property color tb: active || opts.titleBarColor.hslLightness > 0.5
        ? opts.titleBarColor : mix(opts.titleBarColor, Qt.color("black"), 0.18)
    readonly property color tl: lighter(tb)
    readonly property color td: darker(tb)
    // Rahmen: Fensterfarbe des Schemas
    readonly property color fb: active || palette.window.hslLightness > 0.5
        ? palette.window : mix(palette.window, Qt.color("black"), 0.18)
    readonly property color fl: lighter(fb)
    readonly property color fd: darker(fb)
    readonly property color textColor: opts.fontColor

    function readBorders() {
        let d = 0, sides = true, frame = true;
        switch (decorationSettings.borderSize) {
        case DecorationOptions.BorderNone: frame = false; break;
        case DecorationOptions.BorderNoSides: sides = false; break;
        case DecorationOptions.BorderTiny: d = -1; break;
        case DecorationOptions.BorderLarge: d = 2; break;
        case DecorationOptions.BorderVeryLarge: d = 5; break;
        case DecorationOptions.BorderHuge: d = 10; break;
        case DecorationOptions.BorderVeryHuge: d = 16; break;
        case DecorationOptions.BorderOversized: d = 24; break;
        }
        sideSet = frame && sides ? Math.max(1, sideNormal + d) : 0;
        bottomSet = frame ? Math.max(1, bottomNormal + d) : 0;
        borders.setBorders(sideSet);
        borders.bottom = bottomSet;
        borders.setTitle(liftNormal + barHeight + gap);
        maximizedBorders.setTitle(barHeight);
        extendedBorders.setAllBorders(Math.max(0, 6 - sideSet));
    }
    function setPadding() {
        padding.left = 0;
        padding.top = 0;
        padding.right = shadow + over;
        padding.bottom = shadow + over;
    }
    onBarHeightChanged: readBorders()
    onShadowChanged: setPadding()
    onOverChanged: setPadding()

    // Kurzer, harter Schatten in drei Stufen, entlang der Umrissteile
    component Shade: Item {
        id: shade
        required property int offset
        visible: base.shadow > 0
        anchors.fill: parent
        layer.enabled: true
        opacity: 0.1
        Repeater {
            model: base.parts
            Rectangle {
                required property var modelData
                x: modelData.x + shade.offset
                y: modelData.y + shade.offset
                width: modelData.w
                height: modelData.h
                topLeftRadius: modelData.r
                topRightRadius: modelData.r
                color: "black"
            }
        }
    }
    Shade { offset: 2 }
    Shade { offset: 3 }
    Shade { offset: 4 }

    Item {
        id: window
        width: base.width - base.shadow - base.over
        height: base.height - base.shadow - base.over
    }

    Component.onCompleted: {
        readBorders();
        setPadding();
        decoration.installTitleItem(titleItem);
    }
    Connections {
        target: decorationSettings
        function onBorderSizeChanged() { base.readBorders(); }
    }
}
