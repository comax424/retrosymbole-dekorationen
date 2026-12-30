// SPDX-License-Identifier: GPL-2.0-or-later
// Retro-Keramik: Form nach der KWin-Dekoration "Keramik" (KDE 3, Fredrik Höglund, 2002),
// neu gezeichnet im Stil des Symbolthemas Retrosymbole. Alle Farben folgen dem Farbschema.
import QtQuick
import org.kde.kirigami as Kirigami
import org.kde.kwin.decoration

Decoration {
    id: root
    alpha: true

    DecorationOptions { id: options; deco: decoration }
    FontMetrics { id: metrics; font: options.titleFont }

    readonly property bool active: decoration.client.active
    readonly property bool maximized: decoration.client.maximized
    readonly property color ink: "#141414"

    function mix(a, b, t) {
        return Qt.rgba(a.r + (b.r - a.r) * t, a.g + (b.g - a.g) * t, a.b + (b.b - a.b) * t, 1);
    }
    // Inaktive Fenster in dunklen Schemata etwas dunkler, weil manche beiden dieselbe Farbe geben.
    readonly property color base: active || options.titleBarColor.hslLightness > 0.5
        ? options.titleBarColor : mix(options.titleBarColor, Qt.color("black"), 0.18)
    readonly property real tone: 0.3 * base.r + 0.59 * base.g + 0.11 * base.b
    readonly property color light: mix(base, Qt.color("white"), Math.max(0.3, Math.min(0.85, 0.42 + (tone - 0.345) * 1.3)))
    readonly property color dark: mix(base, Qt.color("black"), Math.max(0.3, Math.min(0.6, 0.55 - (tone - 0.345) * 0.9)))
    readonly property color glyphColor: tone < 0.45 ? "white" : ink
    readonly property real gloss: tone < 0.45 ? 0.35 : 0.9

    // Maße: Die Blase des aktiven Fensters steht um "lift" über die Leiste hinaus.
    readonly property int lift: maximized ? 0 : 4
    readonly property int barHeight: Math.max(26, Math.ceil(metrics.height) + 8)
    readonly property int buttonSize: barHeight - 9
    readonly property int shadow: maximized ? 0 : 4
    property int side: 4
    property int bottomBar: 10

    function readBorders() {
        let s = 4, b = 10;
        switch (decorationSettings.borderSize) {
        case DecorationOptions.BorderNone: s = 0; b = 0; break;
        case DecorationOptions.BorderNoSides: s = 0; break;
        case DecorationOptions.BorderTiny: s = 3; b = 7; break;
        case DecorationOptions.BorderLarge: s = 6; b = 12; break;
        case DecorationOptions.BorderVeryLarge: s = 9; b = 15; break;
        case DecorationOptions.BorderHuge: s = 14; b = 20; break;
        case DecorationOptions.BorderVeryHuge: s = 20; b = 26; break;
        case DecorationOptions.BorderOversized: s = 28; b = 34; break;
        }
        side = s;
        bottomBar = b;
        borders.setBorders(s);
        borders.bottom = b;
        borders.setTitle(barHeight + 4);
        maximizedBorders.setTitle(barHeight);
        extendedBorders.setAllBorders(Math.max(0, 6 - s));
    }
    function setPadding() {
        padding.left = 0;
        padding.top = 0;
        padding.right = shadow;
        padding.bottom = shadow;
    }
    onBarHeightChanged: readBorders()
    onShadowChanged: setPadding()

    // Kurzer, harter Schatten in drei Stufen wie bei den Symbolen
    component Shade: Rectangle {
        required property int offset
        visible: root.shadow > 0
        x: offset
        y: root.lift + offset
        width: window.width
        height: window.height - root.lift
        topLeftRadius: 9
        topRightRadius: 9
        color: "black"
        opacity: 0.1
    }
    Shade { offset: 2 }
    Shade { offset: 3 }
    Shade { offset: 4 }

    Item {
        id: window
        width: parent.width - root.shadow
        height: parent.height - root.shadow

        // Kontur und Körper
        Rectangle {
            id: outline
            anchors.fill: parent
            anchors.topMargin: root.lift
            topLeftRadius: root.maximized ? 0 : 9
            topRightRadius: topLeftRadius
            color: root.maximized ? root.base : root.ink

            Rectangle {
                id: body
                anchors.fill: parent
                anchors.margins: root.maximized ? 0 : 1
                topLeftRadius: root.maximized ? 0 : 8
                topRightRadius: topLeftRadius
                color: root.mix(root.base, root.dark, 0.1)
            }
            // Glasur der Titelleiste mit heller Kante
            Rectangle {
                x: body.x
                y: body.y
                width: body.width
                height: root.barHeight - y
                topLeftRadius: body.topLeftRadius
                topRightRadius: body.topRightRadius
                color: root.light
                Rectangle {
                    anchors.fill: parent
                    anchors.leftMargin: root.maximized ? 0 : 1.5
                    anchors.rightMargin: anchors.leftMargin
                    anchors.topMargin: 1.5
                    topLeftRadius: root.maximized ? 0 : 7
                    topRightRadius: topLeftRadius
                    gradient: Gradient {
                        GradientStop { position: 0; color: root.mix(root.light, root.base, 0.45) }
                        GradientStop { position: 0.55; color: root.mix(root.base, root.dark, 0.25) }
                        GradientStop { position: 1; color: root.mix(root.base, root.dark, 0.1) }
                    }
                }
            }
            // Griffleiste unten
            Rectangle {
                visible: !root.maximized && root.bottomBar > 2
                x: 1
                y: parent.height - height - 1
                width: parent.width - 2
                height: root.bottomBar - 2
                gradient: Gradient {
                    GradientStop { position: 0; color: root.light }
                    GradientStop { position: 0.5; color: root.base }
                    GradientStop { position: 1; color: root.dark }
                }
            }
            // Innenkante um den Fensterinhalt
            Rectangle {
                visible: !root.maximized && root.side > 1
                x: root.side - 1
                y: root.barHeight - 1
                width: parent.width - 2 * x
                height: parent.height - y - root.bottomBar + 1
                color: root.ink
            }
        }

        Item {
            id: titleRow
            width: parent.width
            height: root.lift + root.barHeight

            Buttons {
                id: leftButtons
                buttons: options.titleButtonsLeft
                x: root.maximized ? 4 : 8
                y: root.lift + 5
            }
            Buttons {
                id: rightButtons
                buttons: options.titleButtonsRight
                x: parent.width - width - (root.maximized ? 4 : 8)
                y: root.lift + 5
            }

            // Titelblase
            Item {
                id: bubble
                readonly property real room: rightButtons.x - x - 6
                x: leftButtons.x + leftButtons.width + 7
                y: root.active ? 0 : root.lift + 3
                width: Math.max(0, Math.min(room, Math.ceil(caption.implicitWidth) + 50))
                height: root.lift + root.barHeight - y - (root.active ? 1 : 3)
                visible: width > 40

                Rectangle {
                    visible: root.active
                    x: 1.5; y: 2
                    width: parent.width; height: parent.height
                    radius: height / 2
                    color: "black"
                    opacity: 0.3
                }
                Rectangle {
                    anchors.fill: parent
                    radius: height / 2
                    color: root.active ? root.ink : root.dark
                }
                Rectangle {
                    anchors.fill: parent
                    anchors.margins: 1
                    radius: height / 2
                    color: root.light
                }
                Rectangle {
                    anchors.fill: parent
                    anchors.margins: root.active ? 2.4 : 2
                    radius: height / 2
                    gradient: Gradient {
                        GradientStop { position: 0; color: root.mix(root.light, root.base, 0.35) }
                        GradientStop { position: 0.5; color: root.base }
                        GradientStop { position: 1; color: root.mix(root.base, root.dark, root.active ? 0.55 : 0.15) }
                    }
                }
                Kirigami.Icon {
                    id: icon
                    x: 11
                    y: Math.round((parent.height - height) / 2)
                    width: 16
                    height: 16
                    source: decoration.client.icon
                }
                Text {
                    x: caption.x + 1
                    y: caption.y + 1
                    width: caption.width
                    visible: root.active
                    text: caption.text
                    textFormat: Text.PlainText
                    font: caption.font
                    elide: caption.elide
                    color: caption.color.hslLightness > 0.5 ? root.dark : root.light
                    renderType: Text.NativeRendering
                }
                Text {
                    id: caption
                    x: 32
                    y: Math.round((parent.height - height) / 2)
                    width: parent.width - x - 16
                    text: decoration.client.caption
                    textFormat: Text.PlainText
                    font: options.titleFont
                    color: options.fontColor
                    elide: Text.ElideMiddle
                    renderType: Text.NativeRendering
                }
            }
            Component.onCompleted: decoration.installTitleItem(titleRow)
        }
    }

    component Buttons: ButtonGroup {
        spacing: 4
        explicitSpacer: root.buttonSize / 2
        menuButton: Component { KeramikButton { buttonType: DecorationOptions.DecorationButtonMenu } }
        appMenuButton: Component { KeramikButton { buttonType: DecorationOptions.DecorationButtonApplicationMenu } }
        minimizeButton: Component { KeramikButton { buttonType: DecorationOptions.DecorationButtonMinimize } }
        maximizeButton: Component { KeramikButton { objectName: "maximizeButton"; buttonType: DecorationOptions.DecorationButtonMaximizeRestore } }
        keepBelowButton: Component { KeramikButton { buttonType: DecorationOptions.DecorationButtonKeepBelow } }
        keepAboveButton: Component { KeramikButton { buttonType: DecorationOptions.DecorationButtonKeepAbove } }
        helpButton: Component { KeramikButton { buttonType: DecorationOptions.DecorationButtonQuickHelp } }
        shadeButton: Component { KeramikButton { buttonType: DecorationOptions.DecorationButtonShade } }
        allDesktopsButton: Component { KeramikButton { buttonType: DecorationOptions.DecorationButtonOnAllDesktops } }
        closeButton: Component { KeramikButton { buttonType: DecorationOptions.DecorationButtonClose } }
    }

    Component.onCompleted: {
        readBorders();
        setPadding();
    }
    Connections {
        target: decorationSettings
        function onBorderSizeChanged() { root.readBorders(); }
    }
}
