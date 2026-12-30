// SPDX-License-Identifier: GPL-2.0-or-later
// Retro-B II: Form nach "KDE 2 und 3, KWin-Client B II", neu gezeichnet im Stil des Symbolthemas Retrosymbole.
import QtQuick
import QtQuick.Shapes
import org.kde.kirigami as Kirigami
import org.kde.kwin.decoration

KnopfBasis {
    id: k
    size: 16
    wide: isMin ? 9 : isMax ? 19 : 16
    component Kasten: Fase {
        outline: true; diagonal: true
        c1: k.down ? root.td : k.hot ? "white" : root.tl; c2: k.hot ? root.tl : root.tb; c3: k.down ? root.tl : root.td
        light: k.down ? root.td : root.tl; dark: k.down ? root.tl : root.td
    }
    Kasten { visible: k.isMin; y: 8; width: 9; height: 8 }
    Kasten { visible: k.isMax; width: decoration.client.maximized ? 13 : 10; height: width }
    Kasten { visible: k.isMax; x: decoration.client.maximized ? 9 : 5; y: decoration.client.maximized ? 6 : 3; width: decoration.client.maximized ? 10 : 13; height: width }
    Kasten { visible: !k.isMin && !k.isMax; width: 16; height: 16 }
    Zeichen { visible: !k.isMin && !k.isMax && !k.isClose; width: 16; height: 16; type: k.buttonType; color: root.inkOn(root.tb) }
}
