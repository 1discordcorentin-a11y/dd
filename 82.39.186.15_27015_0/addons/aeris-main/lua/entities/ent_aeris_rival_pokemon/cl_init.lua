-- oink.industries
-- lua source: addons/aeris-main/lua/entities/ent_aeris_rival_pokemon/cl_init.lua
include("shared.lua")

function ENT:Health()
	return self:GetCurrentHP()
end

function ENT:GetMaxHealth()
	return self:GetFullHP()
end

