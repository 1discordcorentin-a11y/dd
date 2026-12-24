-- oink.industries
-- lua source: lua/weapons/weapon_sanic_m2_flamethrower/cl_init.lua
include('shared.lua')

SWEP.PrintName			= "M2 Flamethrower"	
SWEP.Slot			= 3
SWEP.SlotPos			= 3
SWEP.DrawAmmo			= false
SWEP.DrawCrosshair		= true
--SWEP.WepSelectIcon		= surface.GetTextureID("weapons/swep_flamethrower_d2k")
SWEP.BounceWeaponIcon		= false

//This is how clients can adjust SFX performance rate
CreateClientConVar( "flamethrower_fx", 2, false, false )
