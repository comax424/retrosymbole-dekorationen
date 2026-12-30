// SPDX-License-Identifier: GPL-2.0-or-later
// Retro-Quartz: Form nach "KDE 2 und 3, KWin-Client Quartz von Karol Szwed", neu gezeichnet im Stil des Symbolthemas Retrosymbole.
import QtQuick
import QtQuick.Shapes
import org.kde.kirigami as Kirigami
import org.kde.kwin.decoration

RetroBasis {
    id: root
    minBar: 22; sideNormal: 5; bottomNormal: 5
    titleItem: bar
    readonly property color c1: active ? mix(tb, td, 0.55) : tb
    readonly property color c2: active ? mix(tl, tb, 0.75) : mix(tl, tb, 0.7)

    Fase {
        visible: !root.maximized
        anchors.fill: parent
        outline: true; c1: root.c1; light: root.mix(root.c1, Qt.color("white"), 0.4); dark: root.td
    }
    Item {
        id: bar
        width: parent.width; height: root.barHeight
        Rectangle { x: root.maximized ? 0 : 2; y: x; width: parent.width - 2 * x; height: parent.height - y; color: root.c1; clip: true
            Rectangle { x: mosaik.x + mosaik.width - 1; width: Math.max(0, parent.width - x); height: parent.height; color: root.c2 }
            Item { // Übergang aus Kacheln
                id: mosaik
                readonly property real cell: parent.height / 4
                width: 9 * cell; height: parent.height
                x: Math.max(0, right.x - width - 12)
                Repeater {
                    model: 36
                    Rectangle {
                        required property int index
                        readonly property int column: index % 9
                        readonly property real t: (column + 0.5) / 9
                        // feste Streuung, damit das Muster bei jedem Fenster gleich ist
                        readonly property real spread: ((index * 7919 + 13) % 64) / 100 - 0.32
                        x: column * mosaik.cell; y: Math.floor(index / 9) * mosaik.cell
                        width: mosaik.cell; height: mosaik.cell
                        color: root.mix(root.c1, root.c2, t)
                        Rectangle { width: parent.width - 1; height: parent.height - 1; color: root.mix(root.c1, root.c2, Math.max(0, Math.min(1, parent.t + parent.spread))) }
                    }
                }
            }
        }
        Gruppe { id: left; buttons: root.options.titleButtonsLeft; spacing: 1; x: 4; y: Math.round((parent.height - 16) / 2) }
        Kirigami.Icon { id: icon; width: 16; height: 16; source: decoration.client.icon; x: left.x + left.width + 5; y: Math.round((parent.height - 16) / 2) }
        Titel {
            x: icon.x + 21; y: Math.round((parent.height - height) / 2)
            width: Math.max(0, right.x - x - 8)
            shadowColor: root.active ? root.td : "transparent"
        }
        Gruppe { id: right; buttons: root.options.titleButtonsRight; spacing: 1; x: parent.width - width - 4; y: left.y }
    }
    Rectangle { // Innenkante um den Inhalt
        visible: !root.maximized && root.side > 1
        x: root.side - 1
        y: root.lift + root.barHeight + root.gap - 1
        width: parent.width - 2 * x
        height: parent.height - y - root.bottomBar + 1
        color: root.ink
    }
}
