-- oink.industries
-- lua source: addons/ld_workshop_misc/lua/weapons/cross_arms_swep/shared.lua
--[[
Only allowed to use in Addons by
​Mattis 'Mattzimann' Krämer
]]--

SWEP.Author					= "Mattzimann & Oninoni & Flynt"
	SWEP.Purpose				= "Croiser les bras dans le dos"
	SWEP.Instructions 			= "Clic pour croiser les bras"

	SWEP.Category 				= "Animations"
	SWEP.PrintName				= "Bras croises dans le dos"
SWEP.Spawnable				= true

SWEP.Base = "animation_swep_base"

if CLIENT then
	function SWEP:GetGesture()
		return {
	        ["ValveBiped.Bip01_R_UpperArm"] = Angle(3.809, 15.382, 2.654),
	        ["ValveBiped.Bip01_R_Forearm"] = Angle(-63.658, 1.8 , -84.928),
	        ["ValveBiped.Bip01_L_UpperArm"] = Angle(3.809, 15.382, 2.654),
	        ["ValveBiped.Bip01_L_Forearm"] = Angle(53.658, -29.718, 31.455),

	        ["ValveBiped.Bip01_R_Thigh"] = Angle(4.829, 0, 0),
	        ["ValveBiped.Bip01_L_Thigh"] = Angle(-8.89, 0, 0),
	    }
	end
end

