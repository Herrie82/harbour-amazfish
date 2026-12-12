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
import QtQuick.Controls.LuneOS 2.0
import LunaNext.Common 0.1

// A label with its value on the right, tapped to change it - LuneOS.Forms'
// LabelAndValue, made tappable. Same API as the other flavours'
// ValueButtonPL (label, value, description, clicked).
Item {
    id: row

    width: parent ? parent.width : implicitWidth
    implicitHeight: delegate.height + desc.height + desc.anchors.topMargin
    height: implicitHeight

    property alias label: lab.text
    property alias value: valueLabel.text
    property alias description: desc.text

    signal clicked

    ItemDelegate {
        id: delegate
        anchors.left: parent.left
        anchors.leftMargin: styler.themeHorizontalPageMargin
        anchors.right: parent.right
        anchors.rightMargin: styler.themeHorizontalPageMargin
        anchors.top: parent.top
        height: Units.gu(6)
        // Drop the style's content padding so the label sits flush to the
        // left edge, in line with the other LuneOS rows.
        leftPadding: 0
        rightPadding: 0
        onClicked: row.clicked()

        Label {
            id: lab
            anchors.left: parent.left
            anchors.right: valueLabel.left
            anchors.rightMargin: Units.gu(1)
            anchors.verticalCenter: parent.verticalCenter
            elide: Text.ElideRight
            font.pixelSize: FontUtils.sizeToPixels("16pt")
        }

        Label {
            id: valueLabel
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            horizontalAlignment: Text.AlignRight
            elide: Text.ElideRight
            font.pixelSize: FontUtils.sizeToPixels("16pt")
        }
    }

    Label {
        id: desc
        anchors.left: delegate.left
        anchors.right: parent.right
        anchors.rightMargin: styler.themeHorizontalPageMargin
        anchors.top: delegate.bottom
        anchors.topMargin: text ? Units.gu(0.5) : 0
        font.pixelSize: FontUtils.sizeToPixels("small")
        height: text ? implicitHeight : 0
        visible: text
        wrapMode: Text.WordWrap
    }
}
