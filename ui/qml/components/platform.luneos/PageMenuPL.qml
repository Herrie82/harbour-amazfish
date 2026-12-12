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

// The page menu. It is still set as the page's footer (PagePL keeps
// "pageMenu: page.footer"), but on LuneOS it draws nothing: a zero-height
// holder for its PageMenuItemPL children. HeaderBarImpl finds it through
// page.footer, and builds the header's overflow menu from menuItems.
Item {
    id: menu

    // Lets HeaderBarImpl tell a LuneOS page menu from an ordinary footer.
    property bool isPageMenu: true
    // The PageMenuItemPL children, for the header to turn into a menu.
    readonly property var menuItems: menu.children

    height: 0
}
