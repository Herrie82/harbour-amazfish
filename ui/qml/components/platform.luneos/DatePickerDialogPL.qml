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

// The birthday picker drawn the LuneOS way. The shared qtcontrols version is a
// masked TextField; on LuneOS the QQC2 style draws that as a small picker pill
// that touch cannot use. Three tumblers (day, month, year) set the date here.
// Same API the other flavours' DatePickerDialogPL has: a "date" property that
// the caller reads once the dialog is accepted.
DialogPL {
    id: dialog

    property date date: new Date()

    // A birthday is in the past, so the year range ends at the current year.
    readonly property int startYear: 1920
    readonly property int endYear: (new Date()).getFullYear()

    property var days: {
        var a = [];
        for (var d = 1; d <= 31; d++)
            a.push(d);
        return a;
    }

    property var years: {
        var a = [];
        for (var y = startYear; y <= endYear; y++)
            a.push(y);
        return a;
    }

    // Short month names in the current locale, built from real dates so the
    // index is always 0 (January) to 11 (December).
    property var months: {
        var a = [];
        for (var m = 0; m < 12; m++)
            a.push(Qt.formatDate(new Date(2000, m, 1), "MMM"));
        return a;
    }

    // Set once the tumblers hold the incoming date, so their first value change
    // does not overwrite "date" before it has been read.
    property bool ready: false

    Item {
        id: content
        width: parent.width
        height: Units.gu(30)

        Row {
            id: row
            anchors.centerIn: parent
            spacing: Units.gu(2)

            Tumbler {
                id: dayT
                width: Units.gu(10)
                height: content.height
                visibleItemCount: 3
                font.pixelSize: FontUtils.sizeToPixels("16pt")
                model: dialog.days
                onCurrentIndexChanged: dialog.sync()
            }

            Tumbler {
                id: monthT
                width: Units.gu(12)
                height: content.height
                visibleItemCount: 3
                font.pixelSize: FontUtils.sizeToPixels("16pt")
                model: dialog.months
                onCurrentIndexChanged: dialog.sync()
            }

            Tumbler {
                id: yearT
                width: Units.gu(14)
                height: content.height
                visibleItemCount: 3
                font.pixelSize: FontUtils.sizeToPixels("16pt")
                model: dialog.years
                onCurrentIndexChanged: dialog.sync()
            }
        }

        // Marks the selected row across all three tumblers.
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
        var d = new Date(date);
        if (isNaN(d))
            d = new Date();
        dayT.currentIndex = d.getDate() - 1;
        monthT.currentIndex = d.getMonth();
        var yi = d.getFullYear() - startYear;
        yearT.currentIndex = (yi >= 0 && yi < years.length) ? yi : years.length - 1;
        ready = true;
        sync();
    }

    // Build the date from the three tumblers, clamping the day to the days the
    // chosen month has, so 31 in February does not roll into March.
    function sync() {
        if (!ready)
            return;
        var y = startYear + yearT.currentIndex;
        var m = monthT.currentIndex;
        var daysInMonth = new Date(y, m + 1, 0).getDate();
        var day = Math.min(dayT.currentIndex + 1, daysInMonth);
        date = new Date(y, m, day);
    }
}
