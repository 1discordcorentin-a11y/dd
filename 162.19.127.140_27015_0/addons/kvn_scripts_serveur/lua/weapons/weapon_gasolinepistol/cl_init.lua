-- oink.industries
-- lua source: addons/kvn_scripts_serveur/lua/weapons/weapon_gasolinepistol/cl_init.lua
include("shared.lua")



















function SWEP:PrimaryAttack()

end

function SWEP:StartFilling(veh)
	net.Start("SV_StartFilling")
	net.WriteEntity(veh)
	net.SendToServer()
end

function SWEP:StopFilling(veh)
	net.Start("SV_StopFilling")
	net.WriteEntity(veh)
	net.SendToServer()

	hook.Remove("Think", "SV_FillerPistol_" .. self:EntIndex())
end

function SWEP:DrawCable()

































end




















































