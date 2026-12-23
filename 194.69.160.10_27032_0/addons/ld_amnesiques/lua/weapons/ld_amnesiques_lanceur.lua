-- oink.industries
-- lua source: addons/ld_amnesiques/lua/weapons/ld_amnesiques_lanceur.lua
if SERVER then AddCSLuaFile() end
SWEP.Base = "ld_amnesiques_base"
SWEP.Spawnable = true
SWEP.AdminOnly = true
SWEP.Category = "LockDown — Protocoles amnésiques"
SWEP.PrintName = "Lanceur de capsules amnésiques"
SWEP.HoldType = "ar2"
SWEP.ViewModel = "models/weapons/v_blazer.mdl"
SWEP.WorldModel = "models/weapons/w_blazer.mdl"
SWEP.UseHands = false
SWEP.Primary = {ClipSize = 6, DefaultClip = 6, Ammo = "none", Automatic = false}

