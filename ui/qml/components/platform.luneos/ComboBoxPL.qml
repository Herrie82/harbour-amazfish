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

// The combo box drawn the LuneOS way, like LuneOS.Forms' LabelAndSelector:
// the label on the left, the selector on the right, both at the platform
// font size. Same API as the other flavours' ComboBoxPL.
Item {
    id: item

    anchors.left: inForm ? undefined : parent.left
    anchors.right: inForm ? undefined : parent.right
    implicitHeight: Math.max(Units.gu(6), val.height) + desc.height + desc.anchors.topMargin
    height: implicitHeight

    property bool  inForm: parent.isFormLayout ? true : false

    property int   currentIndex
    property alias description: desc.text
    property alias model: val.model
    property alias label: lab.text
    property alias value: val.currentText
    property alias textRole: val.textRole

    Label {
        id: lab
        anchors.left: parent.left
        anchors.leftMargin: styler.themeHorizontalPageMargin
        anchors.right: val.left
        anchors.rightMargin: Units.gu(1)
        anchors.verticalCenter: val.verticalCenter
        elide: Text.ElideRight
        font.pixelSize: FontUtils.sizeToPixels("16pt")
    }

    ComboBox {
        id: val
        anchors.right: item.right
        anchors.rightMargin: styler.themeHorizontalPageMargin
        anchors.top: parent.top
        height: Units.gu(5)
        // As wide as there is room for once the label has what it needs, down
        // to a floor that still holds the longest value. Sizing off the
        // label's implicitWidth, not its width, keeps this out of a loop.
        width: Math.max(Units.gu(12),
                        Math.min(Units.gu(24),
                                 item.width - lab.implicitWidth - Units.gu(2)))
        font.pixelSize: FontUtils.sizeToPixels("16pt")
        property bool initialized: false
        onCurrentIndexChanged: {
            if (initialized && currentIndex != item.currentIndex)
                item.currentIndex = currentIndex;
        }
        Component.onCompleted: {
            currentIndex = item.currentIndex;
            initialized = true;
        }
    }

    Label {
        id: desc
        anchors.left: lab.left
        anchors.right: parent.right
        anchors.rightMargin: styler.themeHorizontalPageMargin
        anchors.top: val.bottom
        anchors.topMargin: text ? Units.gu(0.5) : 0
        font.pixelSize: FontUtils.sizeToPixels("small")
        height: text ? implicitHeight : 0
        visible: text
        wrapMode: Text.WordWrap
    }

    function activate() {
        // pass
    }
}
