// SPDX-License-Identifier: GPL-2.0-or-later
// Retro-Modern System: Form nach "KDE 2 und 3, KWin-Client Modern System von Daniel M. Duley", neu gezeichnet im Stil des Symbolthemas Retrosymbole.
import QtQuick
import QtQuick.Shapes
import org.kde.kirigami as Kirigami
import org.kde.kwin.decoration

RetroBasis {
    id: root
    minBar: 23; sideNormal: 5; bottomNormal: 5; overhang: 4
    titleItem: bar
    parts: [{x: 0, y: 0, w: win.width, h: win.height, r: 0}, {x: win.width - 30, y: win.height - 30, w: 30 + over, h: 30 + over, r: 0}]

    Fase { // Winkelgriff
        visible: root.over > 0
        x: parent.width - 30; y: parent.height - 30
        width: 34; height: 34
        outline: true; c1: root.fb; light: root.fl; dark: root.fd
    }
    Fase { // Rahmen
        visible: !root.maximized
        width: parent.width; height: parent.height
        outline: true; c1: root.fb; light: root.fl; dark: root.fd
    }
    Item {
        id: bar
        width: parent.width; height: root.barHeight
        Rectangle {
            x: root.maximized ? 0 : 2; y: x
            width: parent.width - 2 * x; height: parent.height - y
            gradient: Gradient {
                GradientStop { position: 0; color: root.mix(root.tl, root.tb, 0.3) }
                GradientStop { position: 0.5; color: root.tb }
                GradientStop { position: 1; color: root.mix(root.tb, root.td, 0.25) }
            }
        }
        Gruppe { id: left; buttons: root.options.titleButtonsLeft; spacing: 3; x: 5; y: Math.round((parent.height - 16) / 2) + 1 }
        Gruppe { id: right; buttons: root.options.titleButtonsRight; spacing: 3; x: parent.width - width - 5; y: left.y }
        Item { // Rillen und Titel
            id: feld
            x: left.x + left.width + 5; width: Math.max(0, right.x - x - 5); height: parent.height
            readonly property real hole: caption.shownWidth / 2 + 8
            Repeater {
                model: root.active ? Math.floor((root.barHeight - 7) / 3) : 0
                Item {
                    required property int index
                    y: 5 + index * 3
                    component Rille: Item {
                        width: Math.max(0, Math.round(feld.width / 2 - feld.hole))
                        Rectangle { width: parent.width; height: 1; color: root.tl }
                        Rectangle { y: 1; width: parent.width; height: 1; color: root.td }
                    }
                    Rille { }
                    Rille { x: feld.width - width }
                }
            }
            Titel { id: caption; width: parent.width; y: Math.round((parent.height - height) / 2); align: Text.AlignHCenter }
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
