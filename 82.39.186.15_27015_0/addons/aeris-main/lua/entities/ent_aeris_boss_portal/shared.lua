-- oink.industries
-- lua source: addons/aeris-main/lua/entities/ent_aeris_boss_portal/shared.lua
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Portail de boss"
ENT.Author = "Aeris"
ENT.Spawnable = false

function ENT:SetupDataTables()
	self:NetworkVar("String", 0, "BossID")
	self:NetworkVar("Int", 0, "PlayerCount")
	self:NetworkVar("Int", 1, "State")
	self:NetworkVar("Int", 2, "CounterCount")
	self:NetworkVar("Float", 0, "StateEnd")
end

function ENT:GetBossConfig()
	return Aeris.Bosses.Config.Bosses[self:GetBossID()]
end

