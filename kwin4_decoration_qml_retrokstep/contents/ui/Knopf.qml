// SPDX-License-Identifier: GPL-2.0-or-later
// Retro-KStep: Form nach "KDE 2 und kdeartwork, KWin-Client KStep nach NeXT", neu gezeichnet im Stil des Symbolthemas Retrosymbole.
import QtQuick
import QtQuick.Shapes
import org.kde.kirigami as Kirigami
import org.kde.kwin.decoration

KnopfBasis {
    id: k
    size: root.barHeight
    Fase {
        anchors.fill: parent; outline: true; diagonal: true
        c1: root.fl; c2: k.hot ? root.mix(root.fb, root.fl, 0.5) : root.fb; c3: root.fd; light: root.fl; dark: root.fd
    }
    Fase {
        anchors.fill: parent; anchors.margins: 4; diagonal: true
        c1: k.down ? root.fl : root.fd; c2: root.mix(root.fb, root.fd, k.hot ? 0 : 0.3); c3: k.down ? root.fd : root.fl
        light: c1; dark: c3
    }
    Zeichen { anchors.fill: parent; anchors.margins: 3; type: k.buttonType; color: k.isClose && k.hot ? "#e0281a" : root.inkOn(root.fb) }
}
