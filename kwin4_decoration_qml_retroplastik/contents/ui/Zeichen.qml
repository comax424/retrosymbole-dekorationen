// SPDX-License-Identifier: GPL-2.0-or-later
// Knopfzeichen auf einem Raster von 17 x 17
import QtQuick
import QtQuick.Shapes
import org.kde.kwin.decoration

Item {
    id: zeichen
    property int type
    property color color: "black"
    property color shadowColor: "transparent"
    property color outlineColor: "transparent"
    readonly property bool restore: decoration.client.maximized

    readonly property string strokes: {
        switch (type) {
        case DecorationOptions.DecorationButtonClose: return "M5,5L12,12M12,5L5,12";
        case DecorationOptions.DecorationButtonMaximizeRestore:
            return restore ? "M4.75,7.75H10.25V12.25H4.75ZM7,7V4.75H12.25V10H11" : "M4.75,5.25H12.25V12.25H4.75Z";
        case DecorationOptions.DecorationButtonMenu: return "M4.5,6H12.5M4.5,8.5H12.5M4.5,11H12.5";
        case DecorationOptions.DecorationButtonApplicationMenu: return "M5,5H12M5,8H12M8.5,8V12.5";
        case DecorationOptions.DecorationButtonShade: return "M4.5,5H12.5";
        case DecorationOptions.DecorationButtonQuickHelp: return "M6,6.6C6,3.4 11,3.4 11,6.4C11,8.2 8.5,8.2 8.5,10.4M8.5,11.8V13.4";
        }
        return "";
    }
    readonly property string fills: {
        switch (type) {
        case DecorationOptions.DecorationButtonMinimize: return "M4.5,11H12.5V13H4.5Z";
        case DecorationOptions.DecorationButtonMaximizeRestore: return restore ? "" : "M4,4H13V6H4Z";
        case DecorationOptions.DecorationButtonOnAllDesktops: return "M8.5,5L12,8.5L8.5,12L5,8.5Z";
        case DecorationOptions.DecorationButtonKeepAbove: return "M4.5,10L8.5,5L12.5,10Z";
        case DecorationOptions.DecorationButtonKeepBelow: return "M4.5,7L8.5,12L12.5,7Z";
        case DecorationOptions.DecorationButtonShade: return "M5,8H12L8.5,12Z";
        }
        return "";
    }
    component Layer: Shape {
        id: layerShape
        property color tint
        property real grow: 0
        width: 17; height: 17
        scale: zeichen.width / 17
        transformOrigin: Item.TopLeft
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            strokeColor: layerShape.tint
            strokeWidth: (zeichen.type === DecorationOptions.DecorationButtonClose ? 2 : 1.5) + layerShape.grow
            fillColor: "transparent"
            PathSvg { path: zeichen.strokes }
        }
        ShapePath {
            strokeColor: layerShape.grow > 0 ? layerShape.tint : "transparent"
            strokeWidth: layerShape.grow > 0 ? layerShape.grow : -1
            fillColor: layerShape.tint
            PathSvg { path: zeichen.fills }
        }
    }
    Layer { visible: zeichen.shadowColor.a > 0; x: 1; y: 1; tint: zeichen.shadowColor }
    Layer { visible: zeichen.outlineColor.a > 0; tint: zeichen.outlineColor; grow: 2.2 }
    Layer { tint: zeichen.color }
}
