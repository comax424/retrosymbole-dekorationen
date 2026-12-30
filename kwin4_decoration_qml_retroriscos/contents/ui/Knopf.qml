// SPDX-License-Identifier: GPL-2.0-or-later
// Retro-RISC OS: Form nach "KDE 2 und kdeartwork, KWin-Client RISC OS von Rik Hemsley", neu gezeichnet im Stil des Symbolthemas Retrosymbole.
import QtQuick
import QtQuick.Shapes
import org.kde.kirigami as Kirigami
import org.kde.kwin.decoration

KnopfBasis {
    id: k
    size: root.barHeight - 2
    Kachel { anchors.fill: parent; farben: k.isClose && k.hot ? [Qt.color("#ffb0a0"), Qt.color("#e0281a"), Qt.color("#6a0804")] : root.grau; pressed: k.down; hot: k.hot && !k.isClose }
    Zeichen { anchors.fill: parent; anchors.margins: 1; type: k.buttonType; color: "white"; outlineColor: root.ink }
}
