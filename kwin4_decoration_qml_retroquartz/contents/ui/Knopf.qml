// SPDX-License-Identifier: GPL-2.0-or-later
// Retro-Quartz: Form nach "KDE 2 und 3, KWin-Client Quartz von Karol Szwed", neu gezeichnet im Stil des Symbolthemas Retrosymbole.
import QtQuick
import QtQuick.Shapes
import org.kde.kirigami as Kirigami
import org.kde.kwin.decoration

KnopfBasis {
    id: k
    size: 16
    wide: 18
    Zeichen {
        x: k.down ? 1 : 0; y: k.down ? 0 : -1
        width: 18; height: 18; type: k.buttonType
        color: k.hot ? (k.isClose ? "#ffb0a0" : root.tl) : root.textColor
        shadowColor: root.inkOn(root.textColor)
    }
}
