// SPDX-License-Identifier: GPL-2.0-or-later
// Retro-Laptop: Form nach "KDE 2 und 3, KWin-Client Laptop", neu gezeichnet im Stil des Symbolthemas Retrosymbole.
import QtQuick
import QtQuick.Shapes
import org.kde.kirigami as Kirigami
import org.kde.kwin.decoration

KnopfBasis {
    id: k
    size: root.barHeight - 5
    wide: isClose || isMin || isMax ? Math.round(size * 1.5) + 5 : size + 4
    Fase {
        anchors.fill: parent; outline: true; diagonal: true
        c1: k.down ? root.fd : root.fl; c2: k.hot ? root.mix(root.fb, root.fl, 0.5) : root.fb; c3: k.down ? root.fl : root.mix(root.fb, root.fd, 0.6)
        light: k.down ? root.fd : root.fl; dark: k.down ? root.fl : root.fd
    }
    Zeichen { width: k.size; height: k.size; x: Math.round((k.wide - width) / 2); type: k.buttonType; color: k.isClose && k.hot ? "#e0281a" : root.inkOn(root.fb) }
}
