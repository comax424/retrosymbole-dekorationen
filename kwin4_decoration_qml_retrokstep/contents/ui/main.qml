// SPDX-License-Identifier: GPL-2.0-or-later
// Retro-KStep: Form nach "KDE 2 und kdeartwork, KWin-Client KStep nach NeXT", neu gezeichnet im Stil des Symbolthemas Retrosymbole.
import QtQuick
import QtQuick.Shapes
import org.kde.kirigami as Kirigami
import org.kde.kwin.decoration

RetroBasis {
    id: root
    minBar: 23; sideNormal: 1; bottomNormal: 9
    titleItem: bar

    Rectangle { visible: !root.maximized; anchors.fill: parent; color: root.ink }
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
        Fase {
            anchors.fill: parent; outline: true
            c1: root.mix(root.tl, root.tb, 0.3); c2: root.tb; c3: root.mix(root.tb, root.td, 0.45)
            light: root.tl; dark: root.td
        }
        Gruppe { id: left; buttons: root.options.titleButtonsLeft; spacing: -1 }
        Gruppe { id: right; buttons: root.options.titleButtonsRight; spacing: -1; x: parent.width - width }
        Titel {
            x: left.width + 6; width: Math.max(0, right.x - x - 6)
            y: Math.round((parent.height - height) / 2); align: Text.AlignHCenter
        }
    }
    Item { // dreiteilige Griffleiste
        visible: !root.maximized && root.bottomBar > 4
        y: parent.height - height; width: parent.width; height: root.bottomBar
        component Teil: Fase { height: parent.height; outline: true; c1: root.fl; c2: root.fb; c3: root.fd; light: root.fl; dark: root.fd }
        Teil { width: 28 }
        Teil { x: 27; width: parent.width - 54 }
        Teil { x: parent.width - 28; width: 28 }
    }
}
