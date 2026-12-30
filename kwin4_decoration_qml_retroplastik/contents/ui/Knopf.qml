// SPDX-License-Identifier: GPL-2.0-or-later
// Retro-Plastik: Form nach "KDE 3, KWin-Client Plastik von Sandro Giessl", neu gezeichnet im Stil des Symbolthemas Retrosymbole.
import QtQuick
import QtQuick.Shapes
import org.kde.kirigami as Kirigami
import org.kde.kwin.decoration

KnopfBasis {
    id: k
    readonly property color face: isClose && hot ? "#e0281a" : root.body
    Rectangle { anchors.fill: parent; radius: 2; color: root.line }
    Rectangle {
        anchors.fill: parent; anchors.margins: 1; radius: 1.5
        gradient: Gradient {
            GradientStop { position: 0; color: k.down ? root.td : root.mix(k.face, root.tl, k.hot ? 0.95 : 0.75) }
            GradientStop { position: 1; color: root.mix(k.face, root.tl, k.hot && !k.isClose ? 0.45 : 0.15) }
        }
    }
    Zeichen {
        anchors.fill: parent; anchors.margins: 1; type: k.buttonType
        color: root.textColor; shadowColor: root.active ? root.td : "transparent"
    }
}
