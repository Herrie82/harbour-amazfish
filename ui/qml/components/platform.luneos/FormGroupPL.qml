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
import QtQuick.Controls 2.2
// Drawn by the LuneOS style: this is the platform's group box.
import QtQuick.Controls.LuneOS 2.0

// A titled group of rows, drawn as the LuneOS group box - the style's
// GroupBox: a framed box with the title at the top. The other flavours keep
// a plain section header above the rows; only LuneOS boxes them. The title
// is GroupBox's own "title" property.
GroupBox {
    id: group

    default property alias rows: rowsColumn.data

    width: parent ? parent.width : implicitWidth

    Column {
        id: rowsColumn
        width: parent.width
        spacing: styler.themePaddingLarge
    }
}
