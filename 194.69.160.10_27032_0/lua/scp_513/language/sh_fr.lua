-- oink.industries
-- lua source: lua/scp_513/language/sh_fr.lua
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

local LANG_FR = {
    warningsettings = "Seuls les superadministrateurs peuvent modifier ces valeurs, tous les autres rôles ne feront rien",
    radius_bell = "Rayon de l'effet de cloche lorsqu'elle sonne",
    interval_phase_1 = "L'intervalle entre deux phases 1",
    interval_phase_2 = "L'intervalle entre deux phases 2",
    interval_phase_3 = "L'intervalle entre deux phases 3",
    earplugs_swep_name = "Bouchons d'oreille",
    earplugs_swep_purpose = "Vous protège du son de SCP-513.",
    earplugs_swep_instructions = "Clic gauche : mettre / retirer les bouchons. Clic droit : poser les bouchons.",
    earplugs_ent_name = "Boîte de bouchons d'oreille",
}

scp_513.AddLanguage("fr", LANG_FR)
