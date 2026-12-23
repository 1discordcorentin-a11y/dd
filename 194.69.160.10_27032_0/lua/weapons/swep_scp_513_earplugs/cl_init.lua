-- oink.industries
-- lua source: lua/weapons/swep_scp_513_earplugs/cl_init.lua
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

include("shared.lua")

SWEP.PrintName = scp_513.GetTranslation("earplugs_swep_name")
SWEP.Author = "MrMarrant"
SWEP.Purpose = scp_513.GetTranslation("earplugs_swep_purpose")
SWEP.Instructions = scp_513.GetTranslation("earplugs_swep_instructions")
SWEP.DrawCrosshair = false
SWEP.Base = "weapon_base"
SWEP.AutoSwitchTo = false

function SWEP:PreDrawViewModel( vm, weapon, ply )
	if ( self:IsViewModelHidden() ) then return true end --? Hide also the hands
end

