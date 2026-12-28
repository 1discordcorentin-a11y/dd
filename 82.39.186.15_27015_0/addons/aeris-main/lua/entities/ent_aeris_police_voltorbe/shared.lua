-- oink.industries
-- lua source: addons/aeris-main/lua/entities/ent_aeris_police_voltorbe/shared.lua
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Voltorbe de service"
ENT.Author = "Aeris"
ENT.Spawnable = false
ENT.AdminOnly = false

function ENT:SetupDataTables()
	self:NetworkVar("Vector", 0, "ArcStart")
	self:NetworkVar("Vector", 1, "ArcEnd")
	self:NetworkVar("Vector", 2, "ImpactPos")
	self:NetworkVar("Float", 0, "ArcHeight")
	self:NetworkVar("Float", 1, "ArcDuration")
	self:NetworkVar("Float", 2, "LaunchTime")
	self:NetworkVar("Float", 3, "ImpactTime")
	self:NetworkVar("Entity", 0, "StunTarget")
end

function ENT:GetFlightPos()
	local flProgress = math.Clamp((CurTime() - self:GetLaunchTime()) / self:GetArcDuration(), 0, 1)
	local vPos = Aeris.PoliceStun.GetArcPos(self:GetArcStart(), self:GetArcEnd(), self:GetArcHeight(), flProgress)

	return vPos, flProgress
end

