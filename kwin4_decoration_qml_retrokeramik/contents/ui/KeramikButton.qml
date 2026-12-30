// SPDX-License-Identifier: GPL-2.0-or-later
import QtQuick
import QtQuick.Shapes
import org.kde.kwin.decoration

DecorationButton {
    id: button
    readonly property bool isClose: buttonType === DecorationOptions.DecorationButtonClose
    // Wie im Vorbild: Fensterknöpfe eckig, alle übrigen rund
    readonly property bool square: isClose
        || buttonType === DecorationOptions.DecorationButtonMinimize
        || buttonType === DecorationOptions.DecorationButtonMaximizeRestore
    readonly property bool down: pressed || toggled
    readonly property bool warn: isClose && hovered && enabled
    readonly property color face: warn ? "#e0281a" : root.base
    readonly property color faceLight: warn ? "#ffb0a0" : root.light
    readonly property color faceDark: warn ? "#6a0804" : root.dark
    readonly property color faceTop: root.mix(faceLight, face, hovered && !warn ? 0 : 0.15)
    readonly property color faceMiddle: hovered && !warn ? root.mix(face, faceLight, 0.55) : root.mix(faceLight, face, 0.6)

    width: visible ? root.buttonSize : 0
    height: root.buttonSize

    Rectangle {
        anchors.fill: parent
        radius: button.square ? 3 : height / 2
        color: root.ink
    }
    Rectangle {
        anchors.fill: parent
        anchors.margins: 1
        radius: button.square ? 2 : height / 2
        gradient: Gradient {
            GradientStop { position: 0; color: button.down ? button.faceDark : button.faceTop }
            GradientStop { position: 0.5; color: button.down ? button.face : button.faceMiddle }
            GradientStop { position: 1; color: button.down ? button.faceMiddle : button.faceDark }
        }
    }
    // Glanzlicht
    Rectangle {
        visible: !button.down
        x: button.square ? 2 : Math.round(parent.width * 0.25)
        y: 2
        width: parent.width - 2 * x
        height: 1
        color: "white"
        opacity: root.gloss
    }

    Shape {
        width: 17
        height: 17
        scale: button.height / 17
        transformOrigin: Item.TopLeft
        y: button.down ? 1 : 0
        opacity: button.enabled ? 1 : 0.4
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            strokeColor: button.warn ? "white" : root.glyphColor
            strokeWidth: button.isClose ? 2 : 1.5
            fillColor: "transparent"
            PathSvg {
                path: {
                    switch (button.buttonType) {
                    case DecorationOptions.DecorationButtonClose: return "M5,5L12,12M12,5L5,12";
                    case DecorationOptions.DecorationButtonMenu: return "M4.5,6H12.5M4.5,8.5H12.5M4.5,11H12.5";
                    case DecorationOptions.DecorationButtonApplicationMenu: return "M5,5H12M5,8H12M8.5,8V12.5";
                    case DecorationOptions.DecorationButtonShade: return "M4.5,5H12.5";
                    case DecorationOptions.DecorationButtonQuickHelp: return "M6,6.6C6,3.4 11,3.4 11,6.4C11,8.2 8.5,8.2 8.5,10.4M8.5,11.8V13.4";
                    default: return "";
                    }
                }
            }
        }
        ShapePath {
            strokeColor: "transparent"
            fillColor: root.glyphColor
            PathSvg {
                path: {
                    switch (button.buttonType) {
                    case DecorationOptions.DecorationButtonMinimize: return "M4.5,11H12.5V13H4.5Z";
                    case DecorationOptions.DecorationButtonMaximizeRestore:
                        return decoration.client.maximized ? "M4,8L8.5,13L13,8ZM4,4H13V6H4Z" : "M4,9L8.5,4L13,9ZM4,11H13V13H4Z";
                    case DecorationOptions.DecorationButtonOnAllDesktops: return "M8.5,5L12,8.5L8.5,12L5,8.5Z";
                    case DecorationOptions.DecorationButtonKeepAbove: return "M4.5,10L8.5,5L12.5,10Z";
                    case DecorationOptions.DecorationButtonKeepBelow: return "M4.5,7L8.5,12L12.5,7Z";
                    case DecorationOptions.DecorationButtonShade: return "M5,8H12L8.5,12Z";
                    default: return "";
                    }
                }
            }
        }
    }

    Component.onCompleted: {
        if (buttonType === DecorationOptions.DecorationButtonQuickHelp)
            visible = Qt.binding(() => decoration.client.providesContextHelp);
        if (buttonType === DecorationOptions.DecorationButtonApplicationMenu)
            visible = Qt.binding(() => decoration.client.hasApplicationMenu);
    }
}
