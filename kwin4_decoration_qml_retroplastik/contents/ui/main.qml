// SPDX-License-Identifier: GPL-2.0-or-later
// Retro-Plastik: Form nach "KDE 3, KWin-Client Plastik von Sandro Giessl", neu gezeichnet im Stil des Symbolthemas Retrosymbole.
import QtQuick
import QtQuick.Shapes
import org.kde.kirigami as Kirigami
import org.kde.kwin.decoration

RetroBasis {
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
        Kirigami.Icon { id: icon; width: 16; height: 16; source: decoration.client.icon; x: left.x + left.width + 5; y: Math.round((parent.height - 16) / 2) }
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
}
