-- oink.industries
-- lua source: addons/ch_bitminers/lua/entities/ch_bitminer_power_windturbine/shared.lua
ENT.Type = "anim"
ENT.Base = "base_gmodentity"

ENT.PrintName = "Wind Turbine"
ENT.Author = "Crap-Head"
ENT.Category = "Bitminers 2 by Crap-Head"

ENT.Spawnable = true
ENT.AdminSpawnable = true

ENT.RenderGroup = RENDERGROUP_TRANSLUCENT
ENT.AutomaticFrameAdvance = true

function ENT:SetupDataTables()
	self:NetworkVar( "Float", 0, "WattsGenerated" )
	
	self:NetworkVar( "Int", 1, "WindLevel" )
	
	self:NetworkVar( "Entity", 0, "owning_ent" ) -- darkrp owner support
end

-- Perf : appelé à chaque frame par le Think client ; tables de requête/résultat et décalage réutilisés
-- (même trace : start = position, endpos = position + 100000 en Z, filtre = la turbine).
local sky_offset = Vector( 0, 0, 100000 )
local sky_result = {}
local sky_query = { output = sky_result }

function ENT:SkyTrace()
	local start = self:GetPos()
	sky_query.start = start
	sky_query.endpos = start + sky_offset
	sky_query.filter = self

	util.TraceLine( sky_query )

	return sky_result.HitSky
end
