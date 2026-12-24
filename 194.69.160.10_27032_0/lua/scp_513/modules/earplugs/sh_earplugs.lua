-- oink.industries
-- lua source: lua/scp_513/modules/earplugs/sh_earplugs.lua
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

/*
* Returns true if the player is wearing the earplugs.
* @Player ply
*/
function scp_513.HasEarplugs(ply)
    return IsValid(ply) and ply:IsPlayer() and ply:GetNWBool(SCP_513_CONFIG.NWEarplugs, false)
end

