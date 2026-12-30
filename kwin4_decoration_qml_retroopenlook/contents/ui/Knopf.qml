// SPDX-License-Identifier: GPL-2.0-or-later
// Retro-OpenLook: Form nach "kdeartwork, KWin-Client OpenLook nach Sun", neu gezeichnet im Stil des Symbolthemas Retrosymbole.
import QtQuick
import QtQuick.Shapes
import org.kde.kirigami as Kirigami
import org.kde.kwin.decoration

KnopfBasis {
    id: k
    size: root.barHeight - 1
    wide: isMenu ? size + 4 : size
    Fase {
        anchors.fill: parent; outline: true
        c1: k.down ? root.fd : root.fl; c2: k.hot ? root.mix(root.fb, root.fl, 0.5) : root.fb; c3: k.down ? root.fb : root.mix(root.fb, root.fd, 0.5)
        light: k.down ? root.fd : root.fl; dark: k.down ? root.fl : root.fd
    }
    Shape { // Dreieck des Fenstermenüs wie im Vorbild
        visible: k.isMenu
        x: Math.round(k.width / 2) - 6; y: Math.round(k.height / 2) - 3
        preferredRendererType: Shape.CurveRenderer
        ShapePath { strokeColor: "transparent"; strokeWidth: -1; fillColor: root.inkOn(root.fb); PathSvg { path: "M0,0H12L6,7Z" } }
    }
    Zeichen { visible: !k.isMenu; anchors.fill: parent; anchors.margins: 1; type: k.buttonType; color: k.isClose && k.hot ? "#e0281a" : root.inkOn(root.fb) }
}
