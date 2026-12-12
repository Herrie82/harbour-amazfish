/* -*- coding: utf-8-unix -*-
 *
 * Copyright (C) 2018-2020 Rinigus
 *
 * This program is free software: you can redistribute it and/or modify
 * it under the terms of the GNU General Public License as published by
 * the Free Software Foundation, either version 3 of the License, or
 * (at your option) any later version.
 *
 * This program is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 * GNU General Public License for more details.
 *
 * You should have received a copy of the GNU General Public License
 * along with this program.  If not, see <http://www.gnu.org/licenses/>.
 */

import QtQuick 2.9
// The LuneOS style module directly, for StackView and the app menu's Menu /
// MenuItem and the LuneOSMenu attached type. It is the app's style anyway
// (set in main from "useLuneOSStyle"); importing it here avoids a second,
// ambiguous Menu type from a plain QtQuick.Controls import.
import QtQuick.Controls.LuneOS 2.0
import LunaNext.Common 0.1
import Eos.Window 0.1
import LuneOS.System 1.0
import "."

// A webOS card, like LuneOS.Forms/AppWindow. WebOSWindow adopts the size the
// shell grants the card (it arrives as client_size_changed and is smaller than
// the full display: the status bar and gesture area are taken off). A plain
// Qt ApplicationWindow with width/height bound to the display keeps that full
// size and the shell then clips the bottom, hiding each page's footer menu and
// buttons. Settings.displayWidth/Height are only the first size; the shell
// resizes from there.
WebOSWindow {
    id: appWindow
    width: Settings.displayWidth
    height: Settings.displayHeight
    visible: true
    windowType: "_WEBOS_WINDOW_TYPE_CARD"

    property var    cover
    property real   compassOrientationOffset: 0
    property alias  initialPage: pageStack.initialItem
    property string menuPageUrl
    property var    pages: StackPL { }
    property bool   running: visible || keepAliveBackground
    property int    screenHeight: height
    property bool   screenLarge: false
    property int    screenWidth: width
    property bool   keepAlive: false           // not used
    property bool   keepAliveBackground: false // not used

    StackView {
        id: pageStack
        anchors.fill: parent
        focus: true
    }

    // The back gesture arrives as an Escape key (see LunaNext.Common's
    // EventType). There is no Back key, so this is how a page is popped. A
    // window-level Shortcut catches it whatever item has focus; a Keys handler
    // on the StackView is missed once a page (e.g. a chart) takes focus.
    Shortcut {
        sequence: "Esc"
        context: Qt.ApplicationShortcut
        enabled: app.pages.currentIndex > 0
        onActivated: app.pages.pop()
    }

    // The webOS app menu. The status bar's app-name button relaunches the app
    // with {"palm-command": "open-app-menu"}; LaunchParams turns that into
    // onAppMenuRequested. The menu shows the current page's PageMenuPL items,
    // drawn in webOS's Onyx app-menu style (LuneOSMenu.appMenuStyle).
    Menu {
        id: appMenu
        LuneOSMenu.appMenuStyle: true

        // The visible items of the current page's menu, set at open time.
        property var rows: []

        Instantiator {
            model: appMenu.rows
            delegate: MenuItem {
                text: modelData.text ? modelData.text : ""
                enabled: modelData.enabled
                onTriggered: modelData.clicked()
            }
            onObjectAdded: function(index, object) { appMenu.insertItem(index, object); }
            onObjectRemoved: function(index, object) { appMenu.removeItem(object); }
        }
    }

    LaunchParams {
        window: appWindow
        onAppMenuRequested: appWindow.toggleAppMenu()
    }

    Component.onCompleted: {
        pages.ps = pageStack;
        updateOrientation();
    }

    function activate() {
        appWindow.raise();
    }

    function clearPages() {
        // not used in the platforms with menu shown
        // as a page in a stack
    }

    function initPages() {
    }

    function sendSms(text) {
        console.log("Sending SMS is not implemented");
    }

    function showMainMenu() {
        app.push(menuPageUrl);
    }

    // Open (or close) the webOS app menu with the current page's menu items.
    // The status bar relaunches with the same parameters each time, so a
    // second request while the menu is open is a request to dismiss it.
    function toggleAppMenu() {
        if (appMenu.visible) {
            appMenu.close();
            return;
        }
        var page = pageStack.currentItem;
        var src = page && page.footer ? page.footer : null;
        var items = (src && src.isPageMenu === true && src.menuItems) ? src.menuItems : [];
        var vis = [];
        for (var i = 0; i < items.length; ++i)
            if (items[i].visible)
                vis.push(items[i]);
        appMenu.rows = vis;
        if (vis.length > 0)
            appMenu.popup(0, 0);
    }

    function updateOrientation() {
        // blank - webOS handles screen orientation in the compositor
    }
}
