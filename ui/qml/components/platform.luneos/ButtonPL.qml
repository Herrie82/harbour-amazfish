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
import "../platform.qtcontrols" as Base

// The shared button in LuneOS' secondary (grey) style, the default for an
// ordinary action. webOS reserves green for a constructive action and red for
// a destructive one (see the DialogButtonBox role mapping); a plain page button
// is neither, so it stays grey like the buttons in the LuneOS settings apps.
Base.ButtonPL {
    LuneOSButton.mainColor: LuneOSButton.secondaryColor

    // The button image (74x54) is a 9-slice on the left and right only, so its
    // height must stay at the native grid height or the rounded corners and the
    // bottom shadow smear. Pin the control to that height instead of letting the
    // padding grow it. The coloured area is about one grid unit shorter than the
    // image because of the bottom shadow, so lift the label by that much to sit
    // it in the middle of the coloured button rather than low over the shadow.
    height: Units.gu(4)
    topPadding: 0
    bottomPadding: Units.gu(1)
}
