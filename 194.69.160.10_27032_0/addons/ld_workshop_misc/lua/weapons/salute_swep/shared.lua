-- oink.industries
-- lua source: addons/ld_workshop_misc/lua/weapons/salute_swep/shared.lua
--[[
Only allowed to use in Addons by
​Mattis 'Mattzimann' Krämer
]]--

	SWEP.Purpose				= "Saluer militairement"
	SWEP.Instructions 			= "Clic pour saluer"

	SWEP.Category 				= "Animations"
	SWEP.PrintName				= "Salut militaire"
SWEP.Spawnable				= true
SWEP.deactivateOnMove		= 100

SWEP.Base = "animation_swep_base"

if CLIENT then
	function SWEP:GetGesture()
		return {
	        ["ValveBiped.Bip01_R_UpperArm"] = Angle(80, -95, -77.5),
	        ["ValveBiped.Bip01_R_Forearm"] = Angle(35, -125, -5),
	    }
	end
end

