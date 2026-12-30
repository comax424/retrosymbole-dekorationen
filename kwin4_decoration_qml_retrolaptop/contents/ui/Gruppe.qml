// SPDX-License-Identifier: GPL-2.0-or-later
// Knopfgruppe in der vom Benutzer eingestellten Reihenfolge
import QtQuick
import org.kde.kwin.decoration

ButtonGroup {
    explicitSpacer: 8
    menuButton: Component { Knopf { buttonType: DecorationOptions.DecorationButtonMenu } }
    appMenuButton: Component { Knopf { buttonType: DecorationOptions.DecorationButtonApplicationMenu } }
    minimizeButton: Component { Knopf { buttonType: DecorationOptions.DecorationButtonMinimize } }
    keepBelowButton: Component { Knopf { buttonType: DecorationOptions.DecorationButtonKeepBelow } }
    keepAboveButton: Component { Knopf { buttonType: DecorationOptions.DecorationButtonKeepAbove } }
    helpButton: Component { Knopf { buttonType: DecorationOptions.DecorationButtonQuickHelp } }
    shadeButton: Component { Knopf { buttonType: DecorationOptions.DecorationButtonShade } }
    allDesktopsButton: Component { Knopf { buttonType: DecorationOptions.DecorationButtonOnAllDesktops } }
    closeButton: Component { Knopf { buttonType: DecorationOptions.DecorationButtonClose } }
    maximizeButton: Component { Knopf { objectName: "maximizeButton"; buttonType: DecorationOptions.DecorationButtonMaximizeRestore } }
}
