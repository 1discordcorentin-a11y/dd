-- oink.industries
-- lua source: addons/ld_workshop_misc/lua/weapons/comlink_swep/shared.lua
--[[
Only allowed to use in Addons by
​Mattis 'Mattzimann' Krämer
]]--

	SWEP.Purpose				= "Parler au comlink"
	SWEP.Instructions 			= "Clic pour utiliser le comlink"

	SWEP.Category 				= "Animations"
	SWEP.PrintName				= "Comlink"
SWEP.Spawnable				= true

SWEP.Base = "animation_swep_base"

if CLIENT then
	function SWEP:GetGesture()
		return {
	        ["ValveBiped.Bip01_R_UpperArm"] = Angle(32.9448, -103.5211, 2.2273),
	        ["ValveBiped.Bip01_R_Forearm"] = Angle(-90.3271, -31.3616, -41.8804),
	        ["ValveBiped.Bip01_R_Hand"] = Angle(0,0,-24),
	    }
	end
end

