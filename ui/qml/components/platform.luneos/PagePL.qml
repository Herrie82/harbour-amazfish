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
import "."

Page {
    id: page
    header: HeaderBarImpl {
        page: page
        onAccepted: app.pages.navigateForward();
    }
    width: parent ? parent.width : undefined

    // The flat grey gradient of a LuneOS settings page, behind the content.
    background: Rectangle {
        gradient: Gradient {
            GradientStop { position: 0.0; color: Colors.pageGradientTop }
            GradientStop { position: 1.0; color: Colors.pageGradientBottom }
        }
    }

    property string        acceptIconName // for compatibility
    property string        acceptText // for compatibility
    property bool          canNavigateForward: true
    default property alias content: itemCont.data
    readonly property bool empty: false
    property alias         pageMenu: page.footer
    property int           status: StackView.status

    signal pageStatusActivating
    signal pageStatusActive
    signal pageStatusInactive

    Flickable {
        id: flickable
        anchors.fill: parent
        anchors.topMargin: styler.themePaddingLarge
        anchors.bottomMargin: styler.themePaddingLarge
        clip: true
        contentWidth: width
        contentHeight: itemCont.height
        // Stop at the top and bottom instead of bouncing. The bounce let a
        // short page spring back to the top, which looked like the content
        // snapping away at the end of a scroll.
        boundsBehavior: Flickable.StopAtBounds
        ScrollIndicator.vertical: ScrollIndicator { }

        Item {
            id: itemCont
            anchors.horizontalCenter: parent.horizontalCenter
            // The one place the horizontal page margin is applied: inset the
            // whole content column and cap its width, like the LuneOS settings
            // apps' ColumnLayout (margins gu(1), capped). Everything inside -
            // group box frames, section headers, labels and rows - keeps this
            // margin from the screen edge, instead of each row insetting itself.
            width: Math.min(flickable.width - 2 * Units.gu(1.5), Units.gu(56))
            height: childrenRect.height
        }
    }

    onStatusChanged: {
        if (page.status === StackView.Activating) pageStatusActivating();
        else if (page.status === StackView.Active) pageStatusActive();
        else if (page.status === StackView.Inactive) pageStatusInactive()
    }

    function scrollToTop() {
        flickable.contentY = 0;
    }
}
