-- oink.industries
-- lua source: addons/aeris-main/lua/entities/ent_aeris_quest_fish/shared.lua
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Magicarpe chromatique (quête)"
ENT.Author = "Aeris"
ENT.Spawnable = false
ENT.RenderGroup = RENDERGROUP_BOTH

ENT.CALM = 0
ENT.FLEE = 1
ENT.TIRED = 2
ENT.LEAP_TIME = 0.9

function ENT:SetupDataTables()
	self:NetworkVar("Entity", 0, "Runner")
	self:NetworkVar("Int", 0, "Mood")
	self:NetworkVar("Float", 0, "LeapAt")
end

function ENT:IsLeaping()
	return CurTime() < self:GetLeapAt() + self.LEAP_TIME
end

