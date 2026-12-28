-- oink.industries
-- lua source: addons/aeris-main/lua/entities/ent_aeris_boss/shared.lua
local BaseClass = baseclass.Get("ent_aeris_wild_pokemon")

ENT.Base = "ent_aeris_wild_pokemon"
ENT.Type = "nextbot"
ENT.PrintName = "Boss Pokémon"
ENT.Author = "Aeris"
ENT.Spawnable = false
ENT.AdminOnly = true

ENT.AerisBoss = true

function ENT:SetupDataTables()
	BaseClass.SetupDataTables(self)

	self:NetworkVar("String", 1, "BossID")
	self:NetworkVar("Float", 3, "EndsAt")
	self:NetworkVar("Float", 4, "SlamAt")
	self:NetworkVar("String", 2, "AbilityName")
	self:NetworkVar("Float", 5, "AbilityAt")
end

function ENT:GetBossConfig()
	return Aeris.Bosses.Config.Bosses[self:GetBossID()]
end

function ENT:IsEnraged()
	return self:GetCurrentHP() > 0 and self:GetCurrentHP() <= self:GetFullHP() * Aeris.Bosses.Config.EnrageHealth
end

