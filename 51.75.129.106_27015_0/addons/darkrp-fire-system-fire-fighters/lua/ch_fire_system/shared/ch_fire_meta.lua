-- oink.industries
-- lua source: addons/darkrp-fire-system-fire-fighters/lua/ch_fire_system/shared/ch_fire_meta.lua
local PMETA = FindMetaTable( "Player" )
local EMETA = FindMetaTable( "Entity" )

function PMETA:IsFireFighter()
	return CH_FireSystem.Config.AllowedTeams[ team.GetName( self:Team() ) ]
end

function EMETA:IsFireTruck()
	return CH_FireSystem.Config.FiretruckModels[ self:GetModel() ]
end
