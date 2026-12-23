-- oink.industries
-- lua source: addons/kvn_scripts_serveur/lua/svmod/compatibility/sh_compatiblity.lua

function SVMOD:Compatiblity_VCMod_Seat_Fix()
	hook.Remove("CanPlayerEnterVehicle", "VC_VehCanEnter")
end


hook.Add("EntityTakeDamage", "SV_CollisionFix", function(target, dmg)
	if target:IsPlayer() and dmg:GetAttacker() == game.GetWorld() and dmg:GetDamageType() == 1 then
		dmg:SetDamage(0)
	end
end)
