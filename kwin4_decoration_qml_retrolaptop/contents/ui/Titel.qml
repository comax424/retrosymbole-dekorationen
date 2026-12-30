// SPDX-License-Identifier: GPL-2.0-or-later
import QtQuick
import org.kde.kwin.decoration

Item {
    id: titel
    property color color: root.textColor
    property color shadowColor: "transparent"
    property int align: Text.AlignLeft
    readonly property real textWidth: Math.ceil(caption.implicitWidth)
    readonly property real shownWidth: Math.min(textWidth, width)
    implicitHeight: caption.implicitHeight
    Text {
        x: 1; y: 1
        width: parent.width
        visible: titel.shadowColor.a > 0
        text: caption.text
        textFormat: Text.PlainText
        font: caption.font
        elide: caption.elide
        horizontalAlignment: titel.align
        color: titel.shadowColor
        renderType: Text.NativeRendering
    }
    Text {
        id: caption
        width: parent.width
        text: decoration.client.caption
        textFormat: Text.PlainText
        font: root.options.titleFont
        color: titel.color
        elide: Text.ElideMiddle
        horizontalAlignment: titel.align
        renderType: Text.NativeRendering
    }
}
