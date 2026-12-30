// SPDX-License-Identifier: GPL-2.0-or-later
// Retro-Glow: Form nach "kdeartwork, KWin-Client Glow von Henning Burchardt", neu gezeichnet im Stil des Symbolthemas Retrosymbole.
import QtQuick
import QtQuick.Shapes
import org.kde.kirigami as Kirigami
import org.kde.kwin.decoration

KnopfBasis {
    id: k
    size: 18
    readonly property var farben: ({
        [DecorationOptions.DecorationButtonClose]: ["#ffb0a0", "#e0281a", "#6a0804"],
        [DecorationOptions.DecorationButtonMinimize]: ["#d0ffc0", "#3fae3a", "#0f5a18"],
        [DecorationOptions.DecorationButtonMaximizeRestore]: ["#fffbc0", "#e8b020", "#8a5a04"],
        [DecorationOptions.DecorationButtonKeepAbove]: ["#e8d0ff", "#8a4fd0", "#3c1674"],
        [DecorationOptions.DecorationButtonMenu]: ["#ffffff", "#c3c7cd", "#7b818a"]
    })
    readonly property bool bunt: (root.active || hot) && enabled
    readonly property var f: farben[buttonType] ?? ["#c4ecff", "#3d9ad8", "#1a5c9e"]
    readonly property color c1: bunt ? f[0] : root.fl
    readonly property color c2: bunt ? f[1] : root.fb
    readonly property color c3: bunt ? f[2] : root.fd
    Rectangle { // Leuchten unter der Maus
        visible: k.hot; anchors.centerIn: parent; width: 21; height: 21; radius: 11; color: k.c1; opacity: 0.55
    }
    Rectangle { x: 1; y: 1; width: 18; height: 18; radius: 9; color: "black"; opacity: 0.3 }
    Rectangle { width: 18; height: 18; radius: 9; color: root.ink }
    Rectangle {
        x: 1; y: 1; width: 16; height: 16; radius: 8
        gradient: Gradient { GradientStop { position: 0; color: k.c1 } GradientStop { position: 0.5; color: k.c2 } GradientStop { position: 1; color: k.c3 } }
    }
    Rectangle {
        x: 3; y: 3; width: 12; height: 12; radius: 6
        gradient: Gradient {
            GradientStop { position: 0; color: root.mix(k.c2, k.c3, k.hot ? 0.1 : 0.55) }
            GradientStop { position: 1; color: root.mix(k.c1, k.c2, k.hot ? 0.3 : 0.55) }
        }
    }
    Rectangle { x: 5; y: 2; width: 8; height: 2.4; radius: 1.2; color: "white"; opacity: k.down ? 0.2 : 0.75 }
    Zeichen {
        x: 1; y: 1; width: 16; height: 16; type: k.buttonType
        color: k.bunt || root.inkOn(root.fb) != root.ink ? "white" : root.ink
        shadowColor: k.bunt ? root.ink : "transparent"
    }
}
