// SPDX-License-Identifier: GPL-2.0-or-later
// Retro-Modern System: Form nach "KDE 2 und 3, KWin-Client Modern System von Daniel M. Duley", neu gezeichnet im Stil des Symbolthemas Retrosymbole.
import QtQuick
import QtQuick.Shapes
import org.kde.kirigami as Kirigami
import org.kde.kwin.decoration

KnopfBasis {
    id: k
    size: 16
    readonly property color c1: isClose && hot ? "#ffb0a0" : root.tl
    readonly property color c2: isClose && hot ? "#e0281a" : root.tb
    readonly property color c3: isClose && hot ? "#6a0804" : root.td
    Rectangle { anchors.fill: parent; radius: 8; color: root.ink }
    Rectangle {
        anchors.fill: parent; anchors.margins: 1; radius: 7
        gradient: Gradient { GradientStop { position: 0; color: k.down ? k.c3 : k.c1 } GradientStop { position: 1; color: k.down ? k.c1 : k.c3 } }
    }
    Rectangle {
        anchors.fill: parent; anchors.margins: 2.6; radius: 6
        gradient: Gradient { GradientStop { position: 0; color: root.mix(k.c1, k.c2, k.hot ? 0.3 : 0.8) } GradientStop { position: 1; color: root.mix(k.c1, k.c2, k.hot ? 0.1 : 0.35) } }
    }
    Zeichen { width: 14; height: 14; x: 1; y: 1; type: k.buttonType; color: root.inkOn(root.mix(k.c1, k.c2, 0.55)) }
}
