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

import QtQuick 2.0
import LunaNext.Common 0.1
import "../platform.qtcontrols" as Base

// LuneOS reuses the shared qtcontrols styler but scales the one base font
// size to the LuneOS grid unit. The default application font is about 12px
// on device, too small to read; every other size and padding derives from
// themeFontSizeMedium, so setting it here scales the whole UI.
Base.StylerPL {
    themeFontSizeMedium: Math.round(Units.gu(1.4))

    // Zero, so the row components and section headers fill the page content and
    // do not add their own inset. On LuneOS the page margin is applied once, by
    // PagePL insetting the whole content column (like the LuneOS settings apps'
    // ColumnLayout margins), so the group box frames, labels, headers and rows
    // all keep the same margin from the screen edge.
    themeHorizontalPageMargin: 0

    // The settings menu icons. The other flavours take these from the Sailfish
    // or KDE icon theme; LuneOS has neither, so point them at the copies the app
    // already bundles in custom-icons (icons.qrc). The LuneOS IconPL loads a
    // path as a source and tints it, so the white glyphs show on the page.
    property string iconContact: "qrc:/qml/custom-icons/icon-m-contact.png"
    property string iconWatch: "qrc:/qml/custom-icons/icon-m-watch.png"
    property string iconLevels: "qrc:/qml/custom-icons/icon-m-levels.png"
    property string iconAlarm: "qrc:/qml/custom-icons/icon-m-alarm.png"
    property string iconNotifications: "qrc:/qml/custom-icons/icon-m-notifications.png"
    property string iconWeather: "qrc:/qml/custom-icons/icon-m-weather-d212-light.png"
    property string iconDiagnostic: "qrc:/qml/custom-icons/icon-m-diagnostic.png"
    property string iconFavoriteSelected: "qrc:/qml/custom-icons/icon-m-favorite-selected.png"
    property string iconStrava: "qrc:/qml/custom-icons/icon-strava.png"
}
