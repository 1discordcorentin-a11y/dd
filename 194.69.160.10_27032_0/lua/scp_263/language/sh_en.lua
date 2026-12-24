-- oink.industries
-- lua source: lua/scp_263/language/sh_en.lua
-- SCP-263, A representation of a paranormal object on a fictional series on the game Garry's Mod.
-- Copyright (C) 2023  MrMarrant aka BIBI.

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
    Answer_a = "A",
    Answer_b = "B",
    Answer_c = "C",
    Answer_d = "D",

    tuto_answer = "Answer the questions by writing the correct letter in the chat box",

    Warning_setting = "Only Super Admins can modify these values, other roles will have no effect on them.",
    Time_to_burn = "The total time the player is burned",
    Time_to_answer = "The total time the player has for answer the questions",
    Maximum_delimitation_game = "The maximum distance delimitation of the game",
    Enable_anticheat = "Enable the anti cheat system of the game",
}

SCP_263.AddLanguage("en", LANG_EN)
