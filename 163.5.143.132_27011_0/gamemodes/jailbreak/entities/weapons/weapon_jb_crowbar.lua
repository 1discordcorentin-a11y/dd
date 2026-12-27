-- oink.industries
-- lua source: gamemodes/jailbreak/entities/weapons/weapon_jb_crowbar.lua
AddCSLuaFile()

SWEP.Base = "weapon_jb_tool_base"
SWEP.PrintName = "Pied-de-biche"
SWEP.Spawnable = true
SWEP.AdminOnly = true
SWEP.Delay = 0.7
SWEP.ViewModel = "models/weapons/c_crowbar.mdl" -- placeholder
SWEP.WorldModel = "models/weapons/w_crowbar.mdl"
SWEP.HoldType = "melee"

-- Destroyed after 3 broken obstacles (user rule 2026-12-15), internal counter, see weapon_jb_tool_base.lua
SWEP.MaxUses = 3

