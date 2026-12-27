-- oink.industries
-- lua source: gamemodes/jailbreak/entities/weapons/weapon_jb_cutter.lua
AddCSLuaFile()

SWEP.Base = "weapon_jb_tool_base"
SWEP.PrintName = "Grosse pince"
SWEP.Spawnable = true
SWEP.AdminOnly = true
SWEP.Delay = 0.9
-- Workshop 2105192797 (a prop: no hands, no animation): drawn in the hand over the crowbar animations
SWEP.ViewModel = "models/weapons/c_crowbar.mdl"
SWEP.WorldModel = "models/hlvr/characters/larry/props/boltcutter.mdl"
SWEP.HandProp = {
	model = "models/hlvr/characters/larry/props/boltcutter.mdl",
	pos = Vector(4.4, -2.6, 3.75), ang = Angle(0, 45, 180), scale = 1.25, -- held by one handle
	view = true, world = true,
}
SWEP.HoldType = "melee"

-- Destroyed after 3 broken obstacles (user rule 2026-12-15), internal counter, see weapon_jb_tool_base.lua
SWEP.MaxUses = 3

