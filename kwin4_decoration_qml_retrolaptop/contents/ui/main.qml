// SPDX-License-Identifier: GPL-2.0-or-later
// Retro-Laptop: Form nach "KDE 2 und 3, KWin-Client Laptop", neu gezeichnet im Stil des Symbolthemas Retrosymbole.
import QtQuick
import QtQuick.Shapes
import org.kde.kirigami as Kirigami
import org.kde.kwin.decoration

RetroBasis {
    id: root
    minBar: 21; barPad: 4; sideNormal: 4; bottomNormal: 10
    titleItem: bar

    Fase { // Rahmen
        visible: !root.maximized
        width: parent.width; height: parent.height
        outline: true; c1: root.fb; light: root.fl; dark: root.fd
    }
    Item {
        id: bar
        width: parent.width; height: root.barHeight
        readonly property int inset: root.maximized ? 0 : 3
        Rectangle { visible: root.maximized; anchors.fill: parent; color: root.fb }
        Gruppe { id: left; buttons: root.options.titleButtonsLeft; spacing: -1; x: bar.inset; y: bar.inset }
        Gruppe { id: right; buttons: root.options.titleButtonsRight; spacing: -1; x: parent.width - width - bar.inset; y: bar.inset }
        Fase {
            id: feld
            x: left.x + left.width - (left.width > 0 ? 1 : 0); y: bar.inset
            width: Math.max(0, right.x - x + (right.width > 0 ? 1 : 0)); height: root.barHeight - 5
            outline: true
            c1: root.mix(root.tl, root.tb, 0.45); c2: root.tb; c3: root.mix(root.tb, root.td, 0.5)
            light: root.tl; dark: root.td
            Canvas { // Punktmuster, nur aktiv
                id: punkte
                anchors.fill: parent; anchors.margins: 3
                visible: root.active
                readonly property real hole: caption.shownWidth / 2 + 8
                readonly property color a: root.mix(root.tl, Qt.color("white"), 0.4)
                readonly property color b: root.td
                onHoleChanged: requestPaint()
                onAChanged: requestPaint()
                onPaint: {
                    const g = getContext("2d");
                    g.clearRect(0, 0, width, height);
                    for (let r = 0; r * 4 + 2 <= height; r++)
                        for (let x = (r % 2) * 2; x < width - 1; x += 4)
                            if (Math.abs(x - width / 2) > hole) {
                                g.fillStyle = a; g.fillRect(x, r * 4, 1, 1);
                                g.fillStyle = b; g.fillRect(x + 1, r * 4 + 1, 1, 1);
                            }
                }
            }
            Titel { id: caption; x: 6; width: Math.max(0, parent.width - 12); y: Math.round((parent.height - height) / 2); align: Text.AlignHCenter }
        }
    }
    Rectangle { // Innenkante um den Inhalt
        visible: !root.maximized && root.side > 1
        x: root.side - 1
        y: root.lift + root.barHeight + root.gap - 1
        width: parent.width - 2 * x
        height: parent.height - y - root.bottomBar + 1
        color: root.ink
    }
    Item { // dreiteilige Griffleiste
        visible: !root.maximized && root.bottomBar > 4
        y: parent.height - height; width: parent.width; height: root.bottomBar - 1
        component Teil: Fase { height: parent.height; outline: true; c1: root.fl; c2: root.fb; c3: root.fd; light: root.fl; dark: root.fd }
        Teil { x: 25; width: parent.width - 50 }
        Teil { width: 26; c1: root.active ? root.tl : root.fl; c2: root.active ? root.tb : root.fb; c3: root.active ? root.td : root.fd }
        Teil { x: parent.width - 26; width: 26; c1: root.active ? root.tl : root.fl; c2: root.active ? root.tb : root.fb; c3: root.active ? root.td : root.fd }
    }
}
