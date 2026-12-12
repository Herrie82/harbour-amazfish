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

// One entry of a page menu. On LuneOS a page menu is not a bottom toolbar
// (the LuneOS Qt Quick Controls style does not render a Page footer, and the
// card bottom is the gesture area anyway); it is an overflow menu in the
// header. So an item carries no look of its own - it is just the text, state
// and action that HeaderBarImpl turns into a MenuItem. It keeps the API the
// pages use: text, iconName/iconSource, enabled, visible and clicked.
Item {
    id: item

    property string text
    property string iconName
    property string iconSource

    signal clicked()

    // No size and nothing drawn: the header reads these items, it does not
    // lay them out. enabled and visible come from Item and default to true.
    width: 0
    height: 0
}
