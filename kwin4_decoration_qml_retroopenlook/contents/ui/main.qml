// SPDX-License-Identifier: GPL-2.0-or-later
// Retro-OpenLook: Form nach "kdeartwork, KWin-Client OpenLook nach Sun", neu gezeichnet im Stil des Symbolthemas Retrosymbole.
import QtQuick
import QtQuick.Shapes
import org.kde.kirigami as Kirigami
import org.kde.kwin.decoration

RetroBasis {
    id: root
    minBar: 19; barPad: 3; liftNormal: 5; gap: 3; sideNormal: 6; bottomNormal: 6
    titleItem: bar

    Fase { // Rahmen
        visible: !root.maximized
        width: parent.width; height: parent.height
        outline: true; c1: root.fb; light: root.fl; dark: root.fd
    }
    Fase { // zweite Kante
        visible: !root.maximized
        anchors.fill: parent; anchors.margins: 3
        c1: root.fb; light: root.fd; dark: root.fl
    }
    Repeater { // Winkel an den Ecken
        model: root.maximized || root.side < 3 ? 0 : 4
        Item {
            required property int index
            readonly property bool r: index % 2 === 1
            readonly property bool u: index > 1
            x: r ? parent.width - 13 : 0; y: u ? parent.height - 13 : 0
            width: 13; height: 13
            readonly property color face: root.active ? root.mix(root.tl, root.tb, 0.8) : root.fb
            Rectangle { y: parent.u ? 8 : 0; width: 13; height: 5; color: root.ink }
            Rectangle { x: parent.r ? 8 : 0; width: 5; height: 13; color: root.ink }
            Rectangle { x: 1; y: parent.u ? 9 : 1; width: 11; height: 3; color: parent.face }
            Rectangle { x: parent.r ? 9 : 1; y: 1; width: 3; height: 11; color: parent.face }
            Rectangle { x: 1; y: parent.u ? 9 : 1; width: 11; height: 1; color: root.active ? root.tl : root.fl }
            Rectangle { x: parent.r ? 9 : 1; y: 1; width: 1; height: 11; color: root.active ? root.tl : root.fl }
        }
    }
    Rectangle { visible: root.maximized; width: parent.width; height: root.barHeight; color: root.fb }
    Item {
        id: bar
        width: parent.width; height: root.lift + root.barHeight
        Gruppe { id: left; buttons: root.options.titleButtonsLeft; spacing: 3; x: root.maximized ? 2 : 8; y: root.lift + 1 }
        Gruppe { id: right; buttons: root.options.titleButtonsRight; spacing: 3; x: parent.width - width - left.x; y: left.y }
        Fase { // eingelassenes Titelfeld
            id: feld
            visible: root.active
            x: left.x + left.width + 4; y: left.y
            width: Math.max(0, right.x - x - 4); height: root.barHeight - 1
            outline: true
            c1: root.mix(root.tb, root.td, 0.35); c3: root.tb; c2: root.mix(root.tb, root.td, 0.15)
            light: root.td; dark: root.tl
        }
        Titel {
            x: feld.x + 5; width: Math.max(0, feld.width - 10)
            y: feld.y + Math.round((feld.height - height) / 2)
            align: Text.AlignHCenter
            color: root.active ? root.textColor : root.inkOn(root.fb)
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
}
