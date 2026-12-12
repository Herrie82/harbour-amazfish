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
import "../platform.qtcontrols" as Base

// The shared qtcontrols LabelPL defaults to the medium font. On LuneOS the base
// medium size is the small grid font, so standalone labels read too small next
// to the LuneOS form rows, which use a larger font. Default to the large size
// here so page text matches the rest of the LuneOS UI. Callers that set their
// own font.pixelSize still win.
Base.LabelPL {
    font.pixelSize: styler.themeFontSizeLarge
}
