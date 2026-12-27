-- oink.industries
-- lua source: gamemodes/jailbreak/entities/weapons/weapon_jb_hammer.lua
AddCSLuaFile()

SWEP.Base = "weapon_jb_tool_base"
SWEP.PrintName = "Marteau"
SWEP.Spawnable = true
SWEP.AdminOnly = true
SWEP.Delay = 0.6
-- Workshop 2285965501: own animated view model (hands included), the world model has the hand bone
SWEP.ViewModel = "models/weapons/c_hammer.mdl"
SWEP.WorldModel = "models/melee/w_hammer.mdl"
SWEP.ViewModelFOV = 60 -- the one the model was made for
SWEP.SwingAnim = ACT_VM_SECONDARYATTACK -- the only full swing that comes back to the idle pose
SWEP.HoldType = "melee"

-- Destroyed after 3 broken obstacles (user rule 2026-12-15), internal counter, see weapon_jb_tool_base.lua
SWEP.MaxUses = 3

