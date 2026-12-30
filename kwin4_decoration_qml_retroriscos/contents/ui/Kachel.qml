// SPDX-License-Identifier: GPL-2.0-or-later
// Gesprenkelte Kachel mit dreistufiger Kante
import QtQuick

Item {
    id: kachel
    property var farben                 // Licht, Grundton, Schatten
    property bool pressed: false
    property bool hot: false
    readonly property color l: farben[pressed ? 2 : 0]
    readonly property color b: hot ? root.mix(farben[1], farben[0], 0.3) : farben[1]
    readonly property color d: farben[pressed ? 0 : 2]
    Repeater {
        model: 3
        Fase {
            required property int index
            anchors.fill: parent; anchors.margins: index
            c1: kachel.b
            light: root.mix(kachel.l, kachel.b, index * 0.35)
            dark: root.mix(kachel.d, kachel.b, index * 0.3)
        }
    }
    Canvas {
        anchors.fill: parent; anchors.margins: 3
        readonly property color hell: root.mix(kachel.b, kachel.farben[0], 0.4)
        readonly property color dunkel: root.mix(kachel.b, kachel.farben[2], 0.26)
        onHellChanged: requestPaint()
        onDunkelChanged: requestPaint()
        onPaint: {
            const g = getContext("2d");
            g.clearRect(0, 0, width, height);
            let s = 7;                  // feste Streuung statt Zufall
            for (let y = 0; y < height; y++)
                for (let x = 0; x < width; x++) {
                    s = (s * 1103 + 12345) % 65536;
                    const r = s >> 8;
                    if (r < 60) { g.fillStyle = r < 30 ? hell : dunkel; g.fillRect(x, y, 1, 1); }
                }
        }
    }
}
