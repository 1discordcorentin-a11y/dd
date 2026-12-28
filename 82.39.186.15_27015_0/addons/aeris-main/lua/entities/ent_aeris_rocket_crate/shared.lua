-- oink.industries
-- lua source: addons/aeris-main/lua/entities/ent_aeris_rocket_crate/shared.lua
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Colis de la Team Rocket"
ENT.Author = "Aeris"
ENT.Spawnable = false
ENT.RenderGroup = RENDERGROUP_BOTH

function ENT:SetupDataTables()
	self:NetworkVar("Float", 0, "LandAt")
	self:NetworkVar("Float", 1, "Elapsed")
	self:NetworkVar("Float", 2, "OpenAt")
	self:NetworkVar("Float", 3, "OpenedAt")
	self:NetworkVar("Entity", 0, "Holder")
end

function ENT:GetKind()
	return Aeris.MiniEvents:GetKind("colis")
end

function ENT:HasLanded()
	return CurTime() >= self:GetLandAt()
end

function ENT:GetElapsedTime()
	if self:GetOpenAt() == 0 then return self:GetElapsed() end

	return math.min(self:GetKind().OpenTime - (self:GetOpenAt() - CurTime()), self:GetKind().OpenTime)
end

