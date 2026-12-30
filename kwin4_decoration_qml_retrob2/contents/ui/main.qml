// SPDX-License-Identifier: GPL-2.0-or-later
// Retro-B II: Form nach "KDE 2 und 3, KWin-Client B II", neu gezeichnet im Stil des Symbolthemas Retrosymbole.
import QtQuick
import QtQuick.Shapes
import org.kde.kirigami as Kirigami
import org.kde.kwin.decoration

RetroBasis {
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
        Kirigami.Icon { id: icon; width: 16; height: 16; source: decoration.client.icon; x: left.x + left.width + 5; y: Math.round((parent.height - 16) / 2) }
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

    Rectangle { // Innenkante um den Inhalt
        visible: !root.maximized && root.side > 1
        x: root.side - 1
        y: root.lift + root.barHeight + root.gap - 1
        width: parent.width - 2 * x
        height: parent.height - y - root.bottomBar + 1
        color: root.ink
    }
}
