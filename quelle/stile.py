#!/usr/bin/env python3
"""Baut aus gemeinsam/ und den Stilen unten je ein eigenständiges KWin-Paket."""
import json, shutil
from pathlib import Path

HIER = Path(__file__).resolve().parent
KOPF = '''// SPDX-License-Identifier: GPL-2.0-or-later
// Retro-%s: Form nach "%s", neu gezeichnet im Stil des Symbolthemas Retrosymbole.
import QtQuick
import QtQuick.Shapes
import org.kde.kirigami as Kirigami
import org.kde.kwin.decoration

'''
# Bausteine, die mehrere Stile teilen
RAHMEN = '''
    Fase { // Rahmen
        visible: !root.maximized
        width: parent.width; height: parent.height
        outline: true; c1: root.fb; light: root.fl; dark: root.fd
    }'''
INNEN = '''
    Rectangle { // Innenkante um den Inhalt
        visible: !root.maximized && root.side > 1
        x: root.side - 1
        y: root.lift + root.barHeight + root.gap - 1
        width: parent.width - 2 * x
        height: parent.height - y - root.bottomBar + 1
        color: root.ink
    }'''
SYMBOL = "Kirigami.Icon { id: icon; width: 16; height: 16; source: decoration.client.icon; x: %s; y: Math.round((parent.height - 16) / 2) }"
SEITE = '''
    Fase { // Seiten bei breiterem Rahmen
        visible: root.side > 1
        width: parent.width; height: parent.height
        outline: true; c1: root.fb; light: root.fl; dark: root.fd
    }'''
STILE = {}

STILE["b2"] = ("B II", "KDE 2 und 3, KWin-Client B II", '''RetroBasis {
    id: root
    minBar: 23; gap: 4; sideNormal: 5; bottomNormal: 5; overhang: 4
    titleItem: leiste

    property var own: null              // das Fenster zu dieser Dekoration, sobald eindeutig bekannt
    property bool wasMove: false
    readonly property var gruppe: { Verbund.stand; return own ? Verbund.gruppeVon(own) : null; }
    readonly property var members: { Verbund.stand; return gruppe ? gruppe.members : []; }
    readonly property bool front: { Verbund.stand; return !gruppe || gruppe.current === own; }
    readonly property int index: Math.max(0, members.indexOf(own))
    readonly property int others: Math.max(0, members.length - 1)
    readonly property int otherWidth: others ? Math.max(28, Math.min(150, Math.floor((win.width - 230) / others))) : 0

    function suchen() {
        if (!own) {
            own = Verbund.eigenesFenster(decoration.client);
            if (own)
                Verbund.anmelden(own, root);
        }
        if (own && decoration.client.active)
            Verbund.nachVorn(own);
    }
    Timer { interval: 100; running: true; onTriggered: root.suchen() }
    Component.onDestruction: Verbund.abmelden(root)
    Connections {
        target: decoration.client
        function onActiveChanged() { Qt.callLater(root.suchen); }
    }
    Connections {
        target: root.own
        function onInteractiveMoveResizeStarted() { root.wasMove = root.own.move; }
        function onInteractiveMoveResizeFinished() { if (root.wasMove) Qt.callLater(Verbund.abgelegt, root.own); }
        function onFrameGeometryChanged() { Qt.callLater(Verbund.nachziehen); }
        function onMaximizedChanged() { Qt.callLater(Verbund.nachziehen); }
        function onDesktopsChanged() { Qt.callLater(Verbund.nachziehen); }
        function onMinimizedChanged() { Verbund.minimiert(root.own); }
    }
    parts: !front ? [] : [{x: 0, y: 0, w: leiste.width, h: barHeight, r: 0}, {x: 0, y: barHeight, w: win.width, h: win.height - barHeight, r: 0},
            {x: win.width - 44, y: win.height, w: over > 0 ? 44 : 0, h: over, r: 0}]

    // Griff unten rechts, steht über den Rahmen hinaus
    Fase {
        visible: root.over > 0
        x: parent.width - width; y: parent.height - 5
        width: 44; height: 9
        outline: true; c1: root.fl; c2: root.fb; c3: root.fd; light: root.fl; dark: root.fd
    }
    Fase {
        visible: !root.maximized
        y: root.barHeight; width: parent.width; height: parent.height - y
        outline: true; c1: root.fb; light: root.fl; dark: root.fd
    }
    Item { // Reiterleiste; nur das vordere Fenster des Verbunds zeichnet sie
        id: leiste
        visible: root.front
        width: tab.width + root.others * root.otherWidth
        height: root.barHeight
    Repeater { // Reiter der anderen Fenster
        model: root.members
        Item {
            id: other
            required property var modelData
            required property int index
            readonly property color face: root.mix(root.fb, Qt.color("black"), area.containsMouse ? 0.05 : 0.25)
            visible: modelData !== root.own
            x: index < root.index ? index * root.otherWidth : tab.x + tab.width + (index - root.index - 1) * root.otherWidth
            y: 2
            width: root.otherWidth; height: root.barHeight - y
            Fase {
                anchors.fill: parent; outline: true
                c1: root.mix(other.face, Qt.color("white"), 0.15); c2: other.face; c3: other.face
                light: root.mix(other.face, Qt.color("white"), 0.35); dark: root.darker(other.face)
            }
            Kirigami.Icon { id: otherIcon; x: 6; width: 16; height: 16; y: Math.round((parent.height - 16) / 2); source: other.modelData?.icon ?? "" }
            Text {
                x: 26; width: Math.max(0, parent.width - x - 5); visible: width > 12
                y: Math.round((parent.height - height) / 2)
                text: other.modelData?.caption ?? ""; textFormat: Text.PlainText; elide: Text.ElideRight
                font: root.options.titleFont; color: root.inkOn(other.face); renderType: Text.NativeRendering
            }
            MouseArea { id: area; anchors.fill: parent; hoverEnabled: true; onClicked: Verbund.aktivieren(other.modelData) }
        }
    }
    Item { // eigener Reiter
        id: tab
        readonly property int platz: leiste.parent.width - root.others * root.otherWidth
        x: root.index * root.otherWidth
        width: Math.min(platz, buttons.x + buttons.width + 6)
        height: root.barHeight
        Fase {
            width: parent.width; height: parent.height + (root.maximized ? 0 : 3)
            outline: true; diagonal: root.active
            c1: root.tl; c2: root.mix(root.tl, root.tb, 0.6); c3: root.tb
            light: root.tl; dark: root.td
        }
        Rectangle { visible: !root.maximized; x: 1; y: parent.height - 1; width: parent.width - 2; height: 4; color: root.tb }
        Gruppe { id: left; buttons: root.options.titleButtonsLeft; spacing: 5; x: 5; y: Math.round((parent.height - 16) / 2) }
        %s
        Titel {
            id: caption
            x: icon.x + 20
            y: Math.round((parent.height - height) / 2)
            width: Math.max(0, Math.min(textWidth, tab.platz - x - buttons.width - loesen.width - 16))
            color: root.inkOn(root.mix(root.tl, root.tb, 0.6))
        }
        Item { // löst den eigenen Reiter aus dem Verbund
            id: loesen
            visible: root.others > 0
            x: buttons.x - width; y: left.y
            width: visible ? 21 : 0; height: 16
            Rectangle { width: 16; height: 16; color: root.ink; opacity: loesenArea.containsMouse ? 0.35 : 0 }
            Shape {
                width: 16; height: 16
                preferredRendererType: Shape.CurveRenderer
                ShapePath {
                    strokeColor: root.inkOn(root.mix(root.tl, root.tb, 0.8)); strokeWidth: 1.6; fillColor: "transparent"
                    PathSvg { path: "M4,12L12,4M6,4H12V10" }
                }
            }
            MouseArea { id: loesenArea; anchors.fill: parent; hoverEnabled: true; onClicked: Verbund.loesen(root.own) }
        }
        Gruppe {
            id: buttons
            buttons: root.options.titleButtonsRight; spacing: 5
            x: caption.x + caption.width + 9 + loesen.width
            y: left.y
        }
    }
    }
%s
}''' % (SYMBOL % "left.x + left.width + 5", INNEN), '''KnopfBasis {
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
}''')

STILE["plastik"] = ("Plastik", "KDE 3, KWin-Client Plastik von Sandro Giessl", '''RetroBasis {
    id: root
    minBar: 25; barPad: 8; sideNormal: 5; bottomNormal: 5
    titleItem: bar
    readonly property color body: active ? mix(tb, td, 0.2) : tb
    readonly property color line: mix(td, ink, 0.45)
    parts: [{x: 0, y: 0, w: win.width, h: win.height, r: 3}]

    Rectangle { anchors.fill: parent; topLeftRadius: root.maximized ? 0 : 3; topRightRadius: topLeftRadius; color: root.maximized ? root.body : root.line }
    Rectangle {
        anchors.fill: parent; anchors.margins: root.maximized ? 0 : 1
        topLeftRadius: root.maximized ? 0 : 2; topRightRadius: topLeftRadius
        color: root.body
        Rectangle { width: 1; y: 2; height: parent.height - 2; color: root.mix(root.body, root.tl, 0.5); visible: !root.maximized }
        Rectangle { width: 1; x: parent.width - 1; y: 2; height: parent.height - 2; color: root.mix(root.body, root.td, 0.5); visible: !root.maximized }
        Rectangle { height: 1; y: parent.height - 1; width: parent.width; color: root.mix(root.body, root.td, 0.5); visible: !root.maximized }
    }
    Item {
        id: bar
        width: parent.width; height: root.barHeight
        Rectangle {
            x: root.maximized ? 0 : 2; y: root.maximized ? 0 : 1
            width: parent.width - 2 * x; height: parent.height - y
            gradient: Gradient {
                GradientStop { position: 0; color: root.mix(root.body, root.tl, 0.55) }
                GradientStop { position: 0.2; color: root.mix(root.body, root.td, 0.3) }
                GradientStop { position: 1; color: root.body }
            }
            Rectangle { width: parent.width; height: 1; color: root.mix(root.body, root.tl, 0.8) }
        }
        Gruppe { id: left; buttons: root.options.titleButtonsLeft; spacing: 1; x: 6; y: 4 }
        %s
        Titel {
            x: icon.x + 22; y: Math.round((parent.height - height) / 2)
            width: Math.max(0, right.x - x - 6)
            shadowColor: root.active ? root.td : "transparent"
        }
        Gruppe { id: right; buttons: root.options.titleButtonsRight; spacing: 1; x: parent.width - width - 6; y: 4 }
    }
    Rectangle {
        visible: !root.maximized && root.side > 1
        x: root.side - 1; y: root.barHeight - 1
        width: parent.width - 2 * x; height: parent.height - y - root.bottomBar + 1
        color: root.line
    }
}''' % (SYMBOL % "left.x + left.width + 5"), '''KnopfBasis {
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
}''')

STILE["modernsystem"] = ("Modern System", "KDE 2 und 3, KWin-Client Modern System von Daniel M. Duley", '''RetroBasis {
    id: root
    minBar: 23; sideNormal: 5; bottomNormal: 5; overhang: 4
    titleItem: bar
    parts: [{x: 0, y: 0, w: win.width, h: win.height, r: 0}, {x: win.width - 30, y: win.height - 30, w: 30 + over, h: 30 + over, r: 0}]

    Fase { // Winkelgriff
        visible: root.over > 0
        x: parent.width - 30; y: parent.height - 30
        width: 34; height: 34
        outline: true; c1: root.fb; light: root.fl; dark: root.fd
    }%s
    Item {
        id: bar
        width: parent.width; height: root.barHeight
        Rectangle {
            x: root.maximized ? 0 : 2; y: x
            width: parent.width - 2 * x; height: parent.height - y
            gradient: Gradient {
                GradientStop { position: 0; color: root.mix(root.tl, root.tb, 0.3) }
                GradientStop { position: 0.5; color: root.tb }
                GradientStop { position: 1; color: root.mix(root.tb, root.td, 0.25) }
            }
        }
        Gruppe { id: left; buttons: root.options.titleButtonsLeft; spacing: 3; x: 5; y: Math.round((parent.height - 16) / 2) + 1 }
        Gruppe { id: right; buttons: root.options.titleButtonsRight; spacing: 3; x: parent.width - width - 5; y: left.y }
        Item { // Rillen und Titel
            id: feld
            x: left.x + left.width + 5; width: Math.max(0, right.x - x - 5); height: parent.height
            readonly property real hole: caption.shownWidth / 2 + 8
            Repeater {
                model: root.active ? Math.floor((root.barHeight - 7) / 3) : 0
                Item {
                    required property int index
                    y: 5 + index * 3
                    component Rille: Item {
                        width: Math.max(0, Math.round(feld.width / 2 - feld.hole))
                        Rectangle { width: parent.width; height: 1; color: root.tl }
                        Rectangle { y: 1; width: parent.width; height: 1; color: root.td }
                    }
                    Rille { }
                    Rille { x: feld.width - width }
                }
            }
            Titel { id: caption; width: parent.width; y: Math.round((parent.height - height) / 2); align: Text.AlignHCenter }
        }
    }%s
}''' % (RAHMEN, INNEN), '''KnopfBasis {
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
}''')

STILE["quartz"] = ("Quartz", "KDE 2 und 3, KWin-Client Quartz von Karol Szwed", '''RetroBasis {
    id: root
    minBar: 22; sideNormal: 5; bottomNormal: 5
    titleItem: bar
    readonly property color c1: active ? mix(tb, td, 0.55) : tb
    readonly property color c2: active ? mix(tl, tb, 0.75) : mix(tl, tb, 0.7)

    Fase {
        visible: !root.maximized
        anchors.fill: parent
        outline: true; c1: root.c1; light: root.mix(root.c1, Qt.color("white"), 0.4); dark: root.td
    }
    Item {
        id: bar
        width: parent.width; height: root.barHeight
        Rectangle { x: root.maximized ? 0 : 2; y: x; width: parent.width - 2 * x; height: parent.height - y; color: root.c1; clip: true
            Rectangle { x: mosaik.x + mosaik.width - 1; width: Math.max(0, parent.width - x); height: parent.height; color: root.c2 }
            Item { // Übergang aus Kacheln
                id: mosaik
                readonly property real cell: parent.height / 4
                width: 9 * cell; height: parent.height
                x: Math.max(0, right.x - width - 12)
                Repeater {
                    model: 36
                    Rectangle {
                        required property int index
                        readonly property int column: index %% 9
                        readonly property real t: (column + 0.5) / 9
                        // feste Streuung, damit das Muster bei jedem Fenster gleich ist
                        readonly property real spread: ((index * 7919 + 13) %% 64) / 100 - 0.32
                        x: column * mosaik.cell; y: Math.floor(index / 9) * mosaik.cell
                        width: mosaik.cell; height: mosaik.cell
                        color: root.mix(root.c1, root.c2, t)
                        Rectangle { width: parent.width - 1; height: parent.height - 1; color: root.mix(root.c1, root.c2, Math.max(0, Math.min(1, parent.t + parent.spread))) }
                    }
                }
            }
        }
        Gruppe { id: left; buttons: root.options.titleButtonsLeft; spacing: 1; x: 4; y: Math.round((parent.height - 16) / 2) }
        %s
        Titel {
            x: icon.x + 21; y: Math.round((parent.height - height) / 2)
            width: Math.max(0, right.x - x - 8)
            shadowColor: root.active ? root.td : "transparent"
        }
        Gruppe { id: right; buttons: root.options.titleButtonsRight; spacing: 1; x: parent.width - width - 4; y: left.y }
    }%s
}''' % (SYMBOL % "left.x + left.width + 5", INNEN), '''KnopfBasis {
    id: k
    size: 16
    wide: 18
    Zeichen {
        x: k.down ? 1 : 0; y: k.down ? 0 : -1
        width: 18; height: 18; type: k.buttonType
        color: k.hot ? (k.isClose ? "#ffb0a0" : root.tl) : root.textColor
        shadowColor: root.inkOn(root.textColor)
    }
}''')

STILE["laptop"] = ("Laptop", "KDE 2 und 3, KWin-Client Laptop", '''RetroBasis {
    id: root
    minBar: 21; barPad: 4; sideNormal: 4; bottomNormal: 10
    titleItem: bar
%s
    Item {
        id: bar
        width: parent.width; height: root.barHeight
        readonly property int inset: root.maximized ? 0 : 3
        Rectangle { visible: root.maximized; anchors.fill: parent; color: root.fb }
        Gruppe { id: left; buttons: root.options.titleButtonsLeft; spacing: -1; x: bar.inset; y: bar.inset }
        Gruppe { id: right; buttons: root.options.titleButtonsRight; spacing: -1; x: parent.width - width - bar.inset; y: bar.inset }
        Fase {
            id: feld
            x: left.x + left.width - (left.width > 0 ? 1 : 0); y: bar.inset
            width: Math.max(0, right.x - x + (right.width > 0 ? 1 : 0)); height: root.barHeight - 5
            outline: true
            c1: root.mix(root.tl, root.tb, 0.45); c2: root.tb; c3: root.mix(root.tb, root.td, 0.5)
            light: root.tl; dark: root.td
            Canvas { // Punktmuster, nur aktiv
                id: punkte
                anchors.fill: parent; anchors.margins: 3
                visible: root.active
                readonly property real hole: caption.shownWidth / 2 + 8
                readonly property color a: root.mix(root.tl, Qt.color("white"), 0.4)
                readonly property color b: root.td
                onHoleChanged: requestPaint()
                onAChanged: requestPaint()
                onPaint: {
                    const g = getContext("2d");
                    g.clearRect(0, 0, width, height);
                    for (let r = 0; r * 4 + 2 <= height; r++)
                        for (let x = (r %% 2) * 2; x < width - 1; x += 4)
                            if (Math.abs(x - width / 2) > hole) {
                                g.fillStyle = a; g.fillRect(x, r * 4, 1, 1);
                                g.fillStyle = b; g.fillRect(x + 1, r * 4 + 1, 1, 1);
                            }
                }
            }
            Titel { id: caption; x: 6; width: Math.max(0, parent.width - 12); y: Math.round((parent.height - height) / 2); align: Text.AlignHCenter }
        }
    }%s
    Item { // dreiteilige Griffleiste
        visible: !root.maximized && root.bottomBar > 4
        y: parent.height - height; width: parent.width; height: root.bottomBar - 1
        component Teil: Fase { height: parent.height; outline: true; c1: root.fl; c2: root.fb; c3: root.fd; light: root.fl; dark: root.fd }
        Teil { x: 25; width: parent.width - 50 }
        Teil { width: 26; c1: root.active ? root.tl : root.fl; c2: root.active ? root.tb : root.fb; c3: root.active ? root.td : root.fd }
        Teil { x: parent.width - 26; width: 26; c1: root.active ? root.tl : root.fl; c2: root.active ? root.tb : root.fb; c3: root.active ? root.td : root.fd }
    }
}''' % (RAHMEN, INNEN), '''KnopfBasis {
    id: k
    size: root.barHeight - 5
    wide: isClose || isMin || isMax ? Math.round(size * 1.5) + 5 : size + 4
    Fase {
        anchors.fill: parent; outline: true; diagonal: true
        c1: k.down ? root.fd : root.fl; c2: k.hot ? root.mix(root.fb, root.fl, 0.5) : root.fb; c3: k.down ? root.fl : root.mix(root.fb, root.fd, 0.6)
        light: k.down ? root.fd : root.fl; dark: k.down ? root.fl : root.fd
    }
    Zeichen { width: k.size; height: k.size; x: Math.round((k.wide - width) / 2); type: k.buttonType; color: k.isClose && k.hot ? "#e0281a" : root.inkOn(root.fb) }
}''')

STILE["kstep"] = ("KStep", "KDE 2 und kdeartwork, KWin-Client KStep nach NeXT", '''RetroBasis {
    id: root
    minBar: 23; sideNormal: 1; bottomNormal: 9
    titleItem: bar

    Rectangle { visible: !root.maximized; anchors.fill: parent; color: root.ink }%s%s
    Item {
        id: bar
        width: parent.width; height: root.barHeight
        Fase {
            anchors.fill: parent; outline: true
            c1: root.mix(root.tl, root.tb, 0.3); c2: root.tb; c3: root.mix(root.tb, root.td, 0.45)
            light: root.tl; dark: root.td
        }
        Gruppe { id: left; buttons: root.options.titleButtonsLeft; spacing: -1 }
        Gruppe { id: right; buttons: root.options.titleButtonsRight; spacing: -1; x: parent.width - width }
        Titel {
            x: left.width + 6; width: Math.max(0, right.x - x - 6)
            y: Math.round((parent.height - height) / 2); align: Text.AlignHCenter
        }
    }
    Item { // dreiteilige Griffleiste
        visible: !root.maximized && root.bottomBar > 4
        y: parent.height - height; width: parent.width; height: root.bottomBar
        component Teil: Fase { height: parent.height; outline: true; c1: root.fl; c2: root.fb; c3: root.fd; light: root.fl; dark: root.fd }
        Teil { width: 28 }
        Teil { x: 27; width: parent.width - 54 }
        Teil { x: parent.width - 28; width: 28 }
    }
}''' % (SEITE, INNEN), '''KnopfBasis {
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
}''')

STILE["openlook"] = ("OpenLook", "kdeartwork, KWin-Client OpenLook nach Sun", '''RetroBasis {
    id: root
    minBar: 19; barPad: 3; liftNormal: 5; gap: 3; sideNormal: 6; bottomNormal: 6
    titleItem: bar
%s
    Fase { // zweite Kante
        visible: !root.maximized
        anchors.fill: parent; anchors.margins: 3
        c1: root.fb; light: root.fd; dark: root.fl
    }
    Repeater { // Winkel an den Ecken
        model: root.maximized || root.side < 3 ? 0 : 4
        Item {
            required property int index
            readonly property bool r: index %% 2 === 1
            readonly property bool u: index > 1
            x: r ? parent.width - 13 : 0; y: u ? parent.height - 13 : 0
            width: 13; height: 13
            readonly property color face: root.active ? root.mix(root.tl, root.tb, 0.8) : root.fb
            Rectangle { y: parent.u ? 8 : 0; width: 13; height: 5; color: root.ink }
            Rectangle { x: parent.r ? 8 : 0; width: 5; height: 13; color: root.ink }
            Rectangle { x: 1; y: parent.u ? 9 : 1; width: 11; height: 3; color: parent.face }
            Rectangle { x: parent.r ? 9 : 1; y: 1; width: 3; height: 11; color: parent.face }
            Rectangle { x: 1; y: parent.u ? 9 : 1; width: 11; height: 1; color: root.active ? root.tl : root.fl }
            Rectangle { x: parent.r ? 9 : 1; y: 1; width: 1; height: 11; color: root.active ? root.tl : root.fl }
        }
    }
    Rectangle { visible: root.maximized; width: parent.width; height: root.barHeight; color: root.fb }
    Item {
        id: bar
        width: parent.width; height: root.lift + root.barHeight
        Gruppe { id: left; buttons: root.options.titleButtonsLeft; spacing: 3; x: root.maximized ? 2 : 8; y: root.lift + 1 }
        Gruppe { id: right; buttons: root.options.titleButtonsRight; spacing: 3; x: parent.width - width - left.x; y: left.y }
        Fase { // eingelassenes Titelfeld
            id: feld
            visible: root.active
            x: left.x + left.width + 4; y: left.y
            width: Math.max(0, right.x - x - 4); height: root.barHeight - 1
            outline: true
            c1: root.mix(root.tb, root.td, 0.35); c3: root.tb; c2: root.mix(root.tb, root.td, 0.15)
            light: root.td; dark: root.tl
        }
        Titel {
            x: feld.x + 5; width: Math.max(0, feld.width - 10)
            y: feld.y + Math.round((feld.height - height) / 2)
            align: Text.AlignHCenter
            color: root.active ? root.textColor : root.inkOn(root.fb)
        }
    }%s
}''' % (RAHMEN, INNEN), '''KnopfBasis {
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
}''')

STILE["riscos"] = ("RISC OS", "KDE 2 und kdeartwork, KWin-Client RISC OS von Rik Hemsley", '''RetroBasis {
    id: root
    minBar: 25; sideNormal: 1; bottomNormal: 12
    titleItem: bar
    readonly property var grau: [fl, fb, fd]
    readonly property var farbe: active ? [tl, tb, td] : grau

    Rectangle { anchors.fill: parent; color: root.maximized ? "transparent" : root.ink }%s%s
    Item {
        id: bar
        width: parent.width; height: root.barHeight
        Rectangle { anchors.fill: parent; color: root.ink }
        Gruppe { id: left; buttons: root.options.titleButtonsLeft; spacing: 1; x: 1; y: 1 }
        Gruppe { id: right; buttons: root.options.titleButtonsRight; spacing: 1; x: parent.width - width - 1; y: 1 }
        Kachel {
            x: left.x + left.width + (left.width > 0 ? 1 : 0); y: 1
            width: Math.max(0, right.x - x - (right.width > 0 ? 1 : 0)); height: parent.height - 2
            farben: root.farbe
            Titel {
                x: 7; width: Math.max(0, parent.width - 14)
                y: Math.round((parent.height - height) / 2); align: Text.AlignHCenter
                color: root.active ? root.textColor : root.inkOn(root.fb)
            }
        }
    }
    Item { // Griffleiste
        visible: !root.maximized && root.bottomBar > 6
        y: parent.height - root.bottomBar + 1; width: parent.width; height: root.bottomBar - 2
        Kachel { x: 1; width: 30; height: parent.height; farben: root.farbe }
        Kachel { x: 32; width: parent.width - 64; height: parent.height; farben: root.grau }
        Kachel { x: parent.width - 31; width: 30; height: parent.height; farben: root.farbe }
    }
}''' % (SEITE, INNEN), '''KnopfBasis {
    id: k
    size: root.barHeight - 2
    Kachel { anchors.fill: parent; farben: k.isClose && k.hot ? [Qt.color("#ffb0a0"), Qt.color("#e0281a"), Qt.color("#6a0804")] : root.grau; pressed: k.down; hot: k.hot && !k.isClose }
    Zeichen { anchors.fill: parent; anchors.margins: 1; type: k.buttonType; color: "white"; outlineColor: root.ink }
}''')

STILE["glow"] = ("Glow", "kdeartwork, KWin-Client Glow von Henning Burchardt", '''RetroBasis {
    id: root
    minBar: 27; barPad: 9; sideNormal: 5; bottomNormal: 8
    titleItem: bar
%s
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
        %s
        Titel {
            x: icon.x + 22; y: Math.round((parent.height - height) / 2)
            width: Math.max(0, bar.k - bar.height + bar.a - x)
            shadowColor: root.active ? root.td : "transparent"
        }
        Gruppe { id: right; buttons: root.options.titleButtonsRight; spacing: 3; x: parent.width - width - 5; y: left.y }
    }%s
    Fase {
        visible: !root.maximized && root.bottomBar > 4
        y: parent.height - height; width: parent.width; height: root.bottomBar - 1
        outline: true; c1: root.tl; c2: root.tb; c3: root.td; light: root.tl; dark: root.td
    }
}''' % (RAHMEN, SYMBOL % "left.x + left.width + 5", INNEN), '''KnopfBasis {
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
}''')

KACHEL = '''// SPDX-License-Identifier: GPL-2.0-or-later
// Gesprenkelte Kachel mit dreistufiger Kante
import QtQuick

Item {
    id: kachel
    property var farben                 // Licht, Grundton, Schatten
    property bool pressed: false
    property bool hot: false
    readonly property color l: farben[pressed ? 2 : 0]
    readonly property color b: hot ? root.mix(farben[1], farben[0], 0.3) : farben[1]
    readonly property color d: farben[pressed ? 0 : 2]
    Repeater {
        model: 3
        Fase {
            required property int index
            anchors.fill: parent; anchors.margins: index
            c1: kachel.b
            light: root.mix(kachel.l, kachel.b, index * 0.35)
            dark: root.mix(kachel.d, kachel.b, index * 0.3)
        }
    }
    Canvas {
        anchors.fill: parent; anchors.margins: 3
        readonly property color hell: root.mix(kachel.b, kachel.farben[0], 0.4)
        readonly property color dunkel: root.mix(kachel.b, kachel.farben[2], 0.26)
        onHellChanged: requestPaint()
        onDunkelChanged: requestPaint()
        onPaint: {
            const g = getContext("2d");
            g.clearRect(0, 0, width, height);
            let s = 7;                  // feste Streuung statt Zufall
            for (let y = 0; y < height; y++)
                for (let x = 0; x < width; x++) {
                    s = (s * 1103 + 12345) % 65536;
                    const r = s >> 8;
                    if (r < 60) { g.fillStyle = r < 30 ? hell : dunkel; g.fillRect(x, y, 1, 1); }
                }
        }
    }
}
'''

def bauen():
    for kurz, (name, vorbild, haupt, knopf) in STILE.items():
        pid = f"kwin4_decoration_qml_retro{kurz}"
        ui = HIER.parent / pid / "contents/ui"
        ui.mkdir(parents=True, exist_ok=True)
        for f in (HIER / "gemeinsam").glob("*.qml"): shutil.copy(f, ui / f.name)
        (ui / "main.qml").write_text(KOPF % (name, vorbild) + haupt.replace("%%", "%") + "\n")
        (ui / "Knopf.qml").write_text(KOPF % (name, vorbild) + knopf + "\n")
        if "Verbund." in haupt:
            shutil.copy(HIER / "b2-verbund.qml", ui / "Verbund.qml")
            (ui / "qmldir").write_text("singleton Verbund 1.0 Verbund.qml\n")
        if "Kachel" in haupt: (ui / "Kachel.qml").write_text(KACHEL)
        (HIER.parent / pid / "metadata.json").write_text(json.dumps({"KPackageStructure": "KWin/Decoration", "KPlugin": {
            "Id": pid, "Name": f"Retro-{name}", "Description": f"Nach {vorbild}, passend zu Retrosymbole",
            "Version": "0.1", "License": "GPL-2.0-or-later"}}, ensure_ascii=False, indent=4) + "\n")

if __name__ == "__main__": bauen()
