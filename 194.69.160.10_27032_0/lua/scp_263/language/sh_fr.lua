-- oink.industries
-- lua source: lua/scp_263/language/sh_fr.lua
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

local LANG_FR = {
    Answer_a = "A",
    Answer_b = "B",
    Answer_c = "C",
    Answer_d = "D",

    tuto_answer = "Répondez aux questions en écrivant la lettre correcte dans le chat",

    Warning_setting = "Seuls les Super Admins peuvent modifier ces valeurs, les autres rôles n'auront aucun effet sur ces valeurs.",
    Time_to_burn = "Le temps total pendant lequel un joueur est brûlé",
    Time_to_answer = "Le temps total dont dispose le joueur pour répondre aux questions",
    Maximum_delimitation_game = "La distance maximale de délimitation du jeu",
    Enable_anticheat = "Active le système anti-triche du jeu",
}

SCP_263.AddLanguage("fr", LANG_FR)
