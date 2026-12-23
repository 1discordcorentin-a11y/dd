-- oink.industries
-- lua source: addons/ld_workshop_misc/lua/weapons/hololink_swep/shared.lua
--[[
Only allowed to use in Addons by
​Mattis 'Mattzimann' Krämer
]]--

	SWEP.Purpose				= "Utiliser le hololink"
	SWEP.Instructions 			= "Clic pour utiliser le hololink"

	SWEP.Category 				= "Animations"
	SWEP.PrintName				= "Hololink"
SWEP.Spawnable				= true

SWEP.Base = "animation_swep_base"

if CLIENT then
	function SWEP:GetGesture()
		return {
	        ["ValveBiped.Bip01_R_UpperArm"] = Angle(10,-20),
	        ["ValveBiped.Bip01_R_Hand"] = Angle(0,1,50),
	        ["ValveBiped.Bip01_Head1"] = Angle(0,-30,-20),
	        ["ValveBiped.Bip01_R_Forearm"] = Angle(0,-65,39.8863),
	    }
	end
end

