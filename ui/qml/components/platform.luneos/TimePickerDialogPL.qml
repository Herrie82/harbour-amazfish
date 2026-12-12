/* -*- coding: utf-8-unix -*-
 *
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
import QtQuick.Controls.LuneOS 2.0
import LunaNext.Common 0.1
import "."

// The time picker drawn the LuneOS way. The shared qtcontrols version uses
// masked TextFields; on LuneOS the QQC2 style draws those as small picker pills
// that touch cannot use. Two tumblers (hour, minute) set the time here. Same
// API the other flavours' TimePickerDialogPL has: "hour"/"minute" set by the
// caller, and "time" read once the dialog is accepted.
DialogPL {
    id: dialog

    property int hour
    property int minute
    property var time

    property var hours: {
        var a = [];
        for (var i = 0; i < 24; i++)
            a.push(("0" + i).slice(-2));
        return a;
    }

    property var minutes: {
        var a = [];
        for (var i = 0; i < 60; i++)
            a.push(("0" + i).slice(-2));
        return a;
    }

    // Set once the tumblers hold the incoming time, so their first value change
    // does not overwrite "time" before it has been read.
    property bool ready: false

    Item {
        id: content
        width: parent.width
        height: Units.gu(30)

        Row {
            id: row
            anchors.centerIn: parent
            spacing: Units.gu(1)

            Tumbler {
                id: hourT
                width: Units.gu(10)
                height: content.height
                visibleItemCount: 3
                font.pixelSize: FontUtils.sizeToPixels("16pt")
                model: dialog.hours
                onCurrentIndexChanged: dialog.sync()
            }

            Label {
                anchors.verticalCenter: parent.verticalCenter
                text: ":"
                font.pixelSize: FontUtils.sizeToPixels("16pt")
            }

            Tumbler {
                id: minuteT
                width: Units.gu(10)
                height: content.height
                visibleItemCount: 3
                font.pixelSize: FontUtils.sizeToPixels("16pt")
                model: dialog.minutes
                onCurrentIndexChanged: dialog.sync()
            }
        }

        // Marks the selected row across both tumblers.
        Rectangle {
            anchors.horizontalCenter: row.horizontalCenter
            anchors.verticalCenter: row.verticalCenter
            width: row.width
            height: content.height / 3
            color: "transparent"
            border.color: "#888888"
            border.width: 1
            radius: Units.gu(0.5)
        }
    }

    Component.onCompleted: {
        if (time != null && !isNaN(new Date(time))) {
            hour = time.getHours();
            minute = time.getMinutes();
        }
        hourT.currentIndex = (hour >= 0 && hour <= 23) ? hour : 0;
        minuteT.currentIndex = (minute >= 0 && minute <= 59) ? minute : 0;
        ready = true;
        sync();
    }

    function sync() {
        if (!ready)
            return;
        hour = hourT.currentIndex;
        minute = minuteT.currentIndex;
        var t = new Date();
        t.setHours(hour);
        t.setMinutes(minute);
        t.setSeconds(0);
        time = t;
    }
}
