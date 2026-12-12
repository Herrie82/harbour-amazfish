/* -*- coding: utf-8-unix -*-
 *
 * Copyright (C) 2018 Rinigus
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
import QtQuick.Controls 2.2
import LunaNext.Common 0.1
import LuneOS.Forms 1.0

// The Amazfish page header drawn the LuneOS way: LuneOS.Forms' AppHeader -
// the light toolbar, the app icon and a bold title. It keeps the same API
// the other flavours' HeaderBarImpl has (a "page", an "accepted" signal and
// an "acceptDescription"), so the shared pages and dialogs use it unchanged.
//
// The only header action is Accept, for a dialog or a page to navigate
// forward to. A page's menu is not a header button on LuneOS: it is the
// webOS app menu, opened from the status bar's app-name button. The window
// (ApplicationWindowPL) answers that with the current page's PageMenuPL.
AppHeader {
    id: bar

    property var    page
    property string acceptDescription
    signal accepted

    // A shorter header where the screen has little to spare - a phone's
    // width or the Q25's square.
    compact: width < Units.gu(50)
    height: visible ? (compact ? Units.gu(7.5) : Units.gu(10)) : 0
    visible: page && (!(page.empty) || app.pages.currentIndex > 0)

    title: page && page.title ? page.title : ""
    icon: Qt.resolvedUrl("qrc:/icons/172x172/harbour-amazfish-ui.png")

    // No Back key: the back gesture pops the stack, the LuneOS way.
    showBack: false

    // Accept is shown for a dialog, or when a page is attached to be
    // navigated forward to.
    readonly property bool showAccept: page && !page.hideAcceptButton
                                        && (app.pages.hasAttached || !!page.isDialog)

    actionComponent: showAccept ? headerActions : null

    Component {
        id: headerActions
        Button {
            id: acceptButton
            anchors.verticalCenter: parent ? parent.verticalCenter : undefined
            text: bar.acceptDescription !== "" ? bar.acceptDescription : qsTr("Accept")
            enabled: bar.page && bar.page.canNavigateForward === true
            onClicked: bar.accepted()
        }
    }
}
