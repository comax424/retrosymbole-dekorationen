// SPDX-License-Identifier: GPL-2.0-or-later
// Retro-Glow: Form nach "kdeartwork, KWin-Client Glow von Henning Burchardt", neu gezeichnet im Stil des Symbolthemas Retrosymbole.
import QtQuick
import QtQuick.Shapes
import org.kde.kirigami as Kirigami
import org.kde.kwin.decoration

RetroBasis {
    id: root
    minBar: 27; barPad: 9; sideNormal: 5; bottomNormal: 8
    titleItem: bar

    Fase { // Rahmen
        visible: !root.maximized
        width: parent.width; height: parent.height
        outline: true; c1: root.fb; light: root.fl; dark: root.fd
    }
    Item {
        id: bar
        width: parent.width; height: root.barHeight
        readonly property real k: right.x - 4     // Beginn des Knopffelds
        readonly property real a: 9               // Höhe des schmalen Streifens
        Rectangle { visible: root.maximized; anchors.fill: parent; color: root.fb }
        Shape {
            anchors.fill: parent
            preferredRendererType: Shape.CurveRenderer
            ShapePath {
                strokeColor: "transparent"; strokeWidth: -1
                startX: 1; startY: 1
                fillGradient: LinearGradient {
                    x2: bar.k; y2: bar.height * 2
                    GradientStop { position: 0; color: root.mix(root.tl, root.tb, 0.55) }
                    GradientStop { position: 0.5; color: root.tb }
                    GradientStop { position: 1; color: root.mix(root.tb, root.td, 0.75) }
                }
                PathLine { x: bar.width - 1; y: 1 }
                PathLine { x: bar.width - 1; y: bar.a }
                PathLine { x: bar.k; y: bar.a }
                PathLine { x: bar.k - bar.height + bar.a + 1; y: bar.height - 1 }
                PathLine { x: 1; y: bar.height - 1 }
                PathLine { x: 1; y: 1 }
            }
            ShapePath {
                strokeColor: root.fl; fillColor: "transparent"
                startX: bar.width - 1; startY: bar.a + 1.5
                PathLine { x: bar.k + 0.5; y: bar.a + 1.5 }
                PathLine { x: bar.k - bar.height + bar.a + 2.5; y: bar.height }
            }
            ShapePath {
                strokeColor: root.ink; fillColor: "transparent"
                startX: bar.width - 1; startY: bar.a + 0.5
                PathLine { x: bar.k; y: bar.a + 0.5 }
                PathLine { x: bar.k - bar.height + bar.a + 1; y: bar.height - 0.5 }
                PathLine { x: 1; y: bar.height - 0.5 }
            }
        }
        Rectangle { x: 1; y: 1; width: parent.width - 2; height: 1; color: root.tl }
        Gruppe { id: left; buttons: root.options.titleButtonsLeft; spacing: 3; x: 5; y: Math.round((parent.height - 18) / 2) }
        Kirigami.Icon { id: icon; width: 16; height: 16; source: decoration.client.icon; x: left.x + left.width + 5; y: Math.round((parent.height - 16) / 2) }
        Titel {
            x: icon.x + 22; y: Math.round((parent.height - height) / 2)
            width: Math.max(0, bar.k - bar.height + bar.a - x)
            shadowColor: root.active ? root.td : "transparent"
        }
        Gruppe { id: right; buttons: root.options.titleButtonsRight; spacing: 3; x: parent.width - width - 5; y: left.y }
    }
    Rectangle { // Innenkante um den Inhalt
        visible: !root.maximized && root.side > 1
        x: root.side - 1
        y: root.lift + root.barHeight + root.gap - 1
        width: parent.width - 2 * x
        height: parent.height - y - root.bottomBar + 1
        color: root.ink
    }
    Fase {
        visible: !root.maximized && root.bottomBar > 4
        y: parent.height - height; width: parent.width; height: root.bottomBar - 1
        outline: true; c1: root.tl; c2: root.tb; c3: root.td; light: root.tl; dark: root.td
    }
}
