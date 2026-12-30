// SPDX-License-Identifier: GPL-2.0-or-later
// Retro-RISC OS: Form nach "KDE 2 und kdeartwork, KWin-Client RISC OS von Rik Hemsley", neu gezeichnet im Stil des Symbolthemas Retrosymbole.
import QtQuick
import QtQuick.Shapes
import org.kde.kirigami as Kirigami
import org.kde.kwin.decoration

RetroBasis {
    id: root
    minBar: 25; sideNormal: 1; bottomNormal: 12
    titleItem: bar
    readonly property var grau: [fl, fb, fd]
    readonly property var farbe: active ? [tl, tb, td] : grau

    Rectangle { anchors.fill: parent; color: root.maximized ? "transparent" : root.ink }
    Fase { // Seiten bei breiterem Rahmen
        visible: root.side > 1
        width: parent.width; height: parent.height
        outline: true; c1: root.fb; light: root.fl; dark: root.fd
    }
    Rectangle { // Innenkante um den Inhalt
        visible: !root.maximized && root.side > 1
        x: root.side - 1
        y: root.lift + root.barHeight + root.gap - 1
        width: parent.width - 2 * x
        height: parent.height - y - root.bottomBar + 1
        color: root.ink
    }
    Item {
        id: bar
        width: parent.width; height: root.barHeight
        Rectangle { anchors.fill: parent; color: root.ink }
        Gruppe { id: left; buttons: root.options.titleButtonsLeft; spacing: 1; x: 1; y: 1 }
        Gruppe { id: right; buttons: root.options.titleButtonsRight; spacing: 1; x: parent.width - width - 1; y: 1 }
        Kachel {
            x: left.x + left.width + (left.width > 0 ? 1 : 0); y: 1
            width: Math.max(0, right.x - x - (right.width > 0 ? 1 : 0)); height: parent.height - 2
            farben: root.farbe
            Titel {
                x: 7; width: Math.max(0, parent.width - 14)
                y: Math.round((parent.height - height) / 2); align: Text.AlignHCenter
                color: root.active ? root.textColor : root.inkOn(root.fb)
            }
        }
    }
    Item { // Griffleiste
        visible: !root.maximized && root.bottomBar > 6
        y: parent.height - root.bottomBar + 1; width: parent.width; height: root.bottomBar - 2
        Kachel { x: 1; width: 30; height: parent.height; farben: root.farbe }
        Kachel { x: 32; width: parent.width - 64; height: parent.height; farben: root.grau }
        Kachel { x: parent.width - 31; width: 30; height: parent.height; farben: root.farbe }
    }
}
