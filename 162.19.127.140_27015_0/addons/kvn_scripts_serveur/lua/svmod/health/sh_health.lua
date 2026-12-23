-- oink.industries
-- lua source: addons/kvn_scripts_serveur/lua/svmod/health/sh_health.lua





function SVMOD.Metatable:SV_GetHealth()
	return self:GetNW2Int("SV_Health", 0)
end



function SVMOD.Metatable:SV_GetMaxHealth()
	return self:GetNW2Int("SV_MaxHealth", 0)
end



function SVMOD.Metatable:SV_GetPercentHealth()
	return self:SV_GetHealth() / self:SV_GetMaxHealth() * 100
end
