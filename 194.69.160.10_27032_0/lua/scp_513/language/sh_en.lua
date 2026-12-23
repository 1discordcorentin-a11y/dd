-- oink.industries
-- lua source: lua/scp_513/language/sh_en.lua
-- SCP-513, A representation of a paranormal object on a fictional series on the game Garry's Mod.
-- Copyright (C) 2025 MrMarrant.

-- This program is free software: you can redistribute it and/or modify
-- it under the terms of the GNU General Public License as published by
-- the Free Software Foundation, either version 3 of the License, or
-- (at your option) any later version.

-- This program is distributed in the hope that it will be useful,
-- but WITHOUT ANY WARRANTY; without even the implied warranty of
-- MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
-- GNU General Public License for more details.

-- You should have received a copy of the GNU General Public License
-- along with this program.  If not, see <https://www.gnu.org/licenses/>.

local LANG_EN = {
    warningsettings = "Only Super Admins can change these values, all other roles will do nothing.",
    radius_bell = "Radius of the bell effect when it ring.",
    interval_phase_1 = "The interval between two phase 1",
    interval_phase_2 = "The interval between two phase 2",
    interval_phase_3 = "The interval between two phase 3",
    earplugs_swep_name = "Earplugs",
    earplugs_swep_purpose = "Protect yourself from the sound of SCP-513.",
    earplugs_swep_instructions = "Left click: put on / take off the earplugs. Right click: drop the earplugs.",
    earplugs_ent_name = "Earplugs box",
}

scp_513.AddLanguage("en", LANG_EN)
