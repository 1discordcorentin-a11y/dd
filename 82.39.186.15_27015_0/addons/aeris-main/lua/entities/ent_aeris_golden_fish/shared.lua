-- oink.industries
-- lua source: addons/aeris-main/lua/entities/ent_aeris_golden_fish/shared.lua
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Magicarpe doré"
ENT.Author = "Aeris"
ENT.Spawnable = false
ENT.RenderGroup = RENDERGROUP_BOTH

function ENT:SetupDataTables()
	self:NetworkVar("Entity", 0, "Carrier")
	self:NetworkVar("Bool", 0, "Carried")
	self:NetworkVar("Float", 0, "HoldEnd")
	self:NetworkVar("Float", 1, "WonAt")
end

function ENT:IsCarried()
	return self:GetCarried()
end

