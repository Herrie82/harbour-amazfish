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
import LuneOS.Forms 1.0

// A tappable list row. A QQC2 ItemDelegate gives the press feedback and the
// click; the page's own icon and label are laid out on top of it (they are
// not interactive, so the tap still reaches the delegate). The shared
// qtcontrols fallback assigns "color" to an ItemDelegate, which has no such
// property, and reads a Silica-only "theme", so it fails to load under the
// LuneOS style - this override replaces it.
//
// Required API kept: contentHeight, highlighted, menu (unused on touch),
// emphasized, the clicked signal, and children placed inside the row.
Item {
    id: main

    height: contentHeight
    width: parent ? parent.width : implicitWidth

    property real contentHeight
    property bool highlighted: false
    property var  menu
    property bool emphasized: false

    signal clicked

    ItemDelegate {
        id: item
        anchors.fill: parent
        highlighted: main.highlighted || main.emphasized
        onClicked: main.clicked()
    }

    // The etched line between rows, as every LuneOS list has. Hidden on a
    // collapsed row (contentHeight 0) so empty rows do not stack up rules.
    HorizontalSeparator {
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        visible: main.contentHeight > 0
    }
}
