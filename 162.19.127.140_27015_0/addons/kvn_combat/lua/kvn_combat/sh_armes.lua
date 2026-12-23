-- oink.industries
-- lua source: addons/kvn_combat/lua/kvn_combat/sh_armes.lua









local C = KvnCombat.Config


hook.Add("PlayerSwitchWeapon", "KvnCombat_Poings", function(ply, ancienne, nouvelle)
	if not KvnCombat.EnLutte(ply) then return end
	if IsValid(nouvelle) and nouvelle:GetClass() == C.Arme then return end
	return true
end)



hook.Add("StartCommand", "KvnCombat_Accroupi", function(ply, cmd)
	if SERVER then
		local a = KvnCombat.Accroupis
		if not a or not a[ply] then return end
	elseif not ply:GetNW2Bool("kvn_combat_accroupi", false) then
		return
	end
	cmd:SetButtons(bit.bor(cmd:GetButtons(), IN_DUCK))
end)

