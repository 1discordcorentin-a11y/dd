-- oink.industries
-- lua source: addons/ld_workshop_misc/lua/weapons/high_five_swep/shared.lua
--[[
Only allowed to use in Addons by
​Mattis 'Mattzimann' Krämer
]]--

	SWEP.Purpose				= "Faire un high five"
	SWEP.Instructions 			= "Clic pour high five"

	SWEP.Category 				= "Animations"
	SWEP.PrintName				= "High five"
SWEP.Spawnable				= true
SWEP.deactivateOnMove		= 110

SWEP.Base = "animation_swep_base"

if CLIENT then
	function SWEP:GetGesture()
		return {
	        ["ValveBiped.Bip01_L_Forearm"] = Angle(25,-65,25),
	        ["ValveBiped.Bip01_L_UpperArm"] = Angle(-70,-180,70),
	    }
	end
end

