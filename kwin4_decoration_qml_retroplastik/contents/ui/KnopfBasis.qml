// SPDX-License-Identifier: GPL-2.0-or-later
import QtQuick
import org.kde.kwin.decoration

DecorationButton {
    id: knopf
    property real size: root.barHeight - 8
    property real wide: size
    readonly property bool isClose: buttonType === DecorationOptions.DecorationButtonClose
    readonly property bool isMin: buttonType === DecorationOptions.DecorationButtonMinimize
    readonly property bool isMax: buttonType === DecorationOptions.DecorationButtonMaximizeRestore
    readonly property bool isMenu: buttonType === DecorationOptions.DecorationButtonMenu
    readonly property bool down: pressed || toggled
    readonly property bool hot: hovered && enabled
    width: visible ? wide : 0
    height: size
    opacity: enabled ? 1 : 0.55
    Component.onCompleted: {
        if (buttonType === DecorationOptions.DecorationButtonQuickHelp)
            visible = Qt.binding(() => decoration.client.providesContextHelp);
        if (buttonType === DecorationOptions.DecorationButtonApplicationMenu)
            visible = Qt.binding(() => decoration.client.hasApplicationMenu);
    }
}
