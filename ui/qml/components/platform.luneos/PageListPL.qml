/* -*- coding: utf-8-unix -*-
 *
 * Copyright (C) 2018 Rinigus
 * Copyright (C) 2026 Herman van Hazendonk <github.com@herrie.org>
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
import "."

// The shared qtcontrols PageListPL fills the whole width, so its rows sit flush
// to the screen edge. On LuneOS the list is inset the same way PagePL insets a
// page's content - centred, with a horizontal margin and a width cap - so the
// menu rows and their dividers line up with every settings page.
Page {
    id: page
    header: HeaderBarImpl {
        page: page
        onAccepted: app.pages.navigateForward();
    }
    width: parent ? parent.width : undefined

    // The same flat grey gradient PagePL uses, so the menu matches the settings
    // pages instead of showing the plain style background.
    background: Rectangle {
        gradient: Gradient {
            GradientStop { position: 0.0; color: Colors.pageGradientTop }
            GradientStop { position: 1.0; color: Colors.pageGradientBottom }
        }
    }

    property string acceptIconName // for compatibility
    property string acceptText // for compatibility
    property bool   active: page.status === StackView.Active
    property bool   canNavigateForward: true
    property alias  currentIndex: listView.currentIndex
    property alias  delegate: listView.delegate
    // has to be Component, so wrap it as Component { Item {} }
    property var    headerExtra
    property alias  model: listView.model
    property alias  pageMenu: page.footer
    property alias  placeholderEnabled: viewPlaceholder.visible
    property alias  placeholderText: viewPlaceholder.text
    property int    status: StackView.status

    signal pageStatusActivating
    signal pageStatusActive
    signal pageStatusInactive

    ListView {
        id: listView

        anchors.top: parent.top
        anchors.bottom: parent.bottom
        anchors.topMargin: styler.themePaddingLarge
        anchors.bottomMargin: styler.themePaddingLarge
        anchors.horizontalCenter: parent.horizontalCenter
        width: Math.min(parent.width - 2 * Units.gu(1.5), Units.gu(56))
        ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded }

        header: Column {
            // Only reserve the gap when there is extra header content; without
            // it the list already has its own top margin, so an empty header
            // here just doubles the space above the first row.
            height: headerExtraLoader.active ? headerExtraLoader.height + styler.themePaddingLarge : 0
            width: parent.width

            Loader {
                id: headerExtraLoader
                active: sourceComponent ? true : false
                width: parent.width
                sourceComponent: page.headerExtra
            }
        }
    }

    Label {
        id: viewPlaceholder
        anchors.fill: parent
        anchors.margins: styler.themeHorizontalPageMargin
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        wrapMode: Text.WordWrap
        // The default Label font is the raw app font (~12px), too small for an
        // empty-state message; scale it up like the rest of the LuneOS UI.
        font.pixelSize: styler.themeFontSizeLarge
    }

    onStatusChanged: {
        if (page.status === StackView.Activating) pageStatusActivating();
        else if (page.status === StackView.Active) pageStatusActive();
        else if (page.status === StackView.Inactive) pageStatusInactive()
    }

    function positionViewAtIndex(i) {
        listView.positionViewAtIndex(i, ListView.Center);
    }

}
