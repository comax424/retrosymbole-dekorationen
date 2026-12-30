// SPDX-License-Identifier: GPL-2.0-or-later
// Fläche mit Verlauf und einer Licht- und Schattenkante
import QtQuick
import QtQuick.Shapes

Item {
    id: fase
    property color c1: "gray"
    property color c2: c1
    property color c3: c2
    property color light: "white"
    property color dark: "black"
    property bool diagonal: false
    property bool outline: false
    readonly property int o: outline ? 1 : 0

    Rectangle { visible: fase.outline; anchors.fill: parent; color: "#141414" }
    Rectangle {
        visible: !fase.diagonal
        anchors.fill: parent
        anchors.margins: fase.o
        gradient: Gradient {
            GradientStop { position: 0; color: fase.c1 }
            GradientStop { position: 0.5; color: fase.c2 }
            GradientStop { position: 1; color: fase.c3 }
        }
    }
    Shape {
        visible: fase.diagonal
        x: fase.o; y: fase.o
        width: fase.width - 2 * fase.o
        height: fase.height - 2 * fase.o
        ShapePath {
            strokeColor: "transparent"
            strokeWidth: -1
            fillGradient: LinearGradient {
                x2: fase.width; y2: fase.height
                GradientStop { position: 0; color: fase.c1 }
                GradientStop { position: 0.5; color: fase.c2 }
                GradientStop { position: 1; color: fase.c3 }
            }
            PathLine { x: fase.width - 2 * fase.o; y: 0 }
            PathLine { x: fase.width - 2 * fase.o; y: fase.height - 2 * fase.o }
            PathLine { x: 0; y: fase.height - 2 * fase.o }
            PathLine { x: 0; y: 0 }
        }
    }
    Rectangle { x: fase.o; y: fase.o; width: parent.width - 2 * x; height: 1; color: fase.light }
    Rectangle { x: fase.o; y: fase.o; width: 1; height: parent.height - 2 * y; color: fase.light }
    Rectangle { x: fase.o; y: parent.height - 1 - fase.o; width: parent.width - 2 * x; height: 1; color: fase.dark }
    Rectangle { x: parent.width - 1 - fase.o; y: fase.o; width: 1; height: parent.height - 2 * y; color: fase.dark }
}
