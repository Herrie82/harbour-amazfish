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

// Label on the left, field on the right - LuneOS.Forms' LabelAndTextField.
// The label sits flush to the left edge, as every LuneOS row does, so a
// group that mixes rows lines them up. Same API as the other flavours'
// TextFieldPL.
Item {
    id: row

    height: childrenRect.height
    width: parent ? parent.width : implicitWidth

    property alias acceptableInput: entry.acceptableInput
    property alias description: desc.text
    property alias inputMethodHints: entry.inputMethodHints
    property alias label: lab.text
    property alias placeholderText: entry.placeholderText
    property alias echoMode: entry.echoMode
    property alias text: entry.text
    property alias validator: entry.validator

    signal enter

    Label {
        id: lab
        anchors.left: parent.left
        anchors.leftMargin: styler.themeHorizontalPageMargin
        anchors.baseline: entry.baseline
        font.pixelSize: FontUtils.sizeToPixels("16pt")
    }

    TextField {
        id: entry
        anchors.left: lab.right
        anchors.leftMargin: Units.gu(1)
        anchors.right: parent.right
        anchors.rightMargin: styler.themeHorizontalPageMargin
        font.pixelSize: FontUtils.sizeToPixels("16pt")
        rightPadding: clearButton.width + clearButton.anchors.leftMargin + styler.themePaddingMedium
        Keys.onReturnPressed: row.enter()

        IconButtonPL {
            id: clearButton
            anchors.right: parent.right
            anchors.rightMargin: styler.themePaddingMedium
            anchors.verticalCenter: parent.verticalCenter
            iconName: styler.iconEditClear
            iconHeight: styler.themeFontSizeMedium
            visible: parent.text && entry.activeFocus
            onClicked: parent.text = ""
        }
    }

    Label {
        id: desc
        anchors.left: parent.left
        anchors.leftMargin: styler.themeHorizontalPageMargin
        anchors.right: parent.right
        anchors.rightMargin: styler.themeHorizontalPageMargin
        anchors.top: entry.bottom
        anchors.topMargin: text ? Units.gu(0.5) : 0
        font.pixelSize: FontUtils.sizeToPixels("small")
        height: text ? implicitHeight : 0
        visible: text
        wrapMode: Text.WordWrap
    }
}
