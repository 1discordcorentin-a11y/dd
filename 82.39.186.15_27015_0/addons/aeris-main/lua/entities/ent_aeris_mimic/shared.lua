-- oink.industries
-- lua source: addons/aeris-main/lua/entities/ent_aeris_mimic/shared.lua
local BaseClass = baseclass.Get("ent_aeris_wild_pokemon")

ENT.Base = "ent_aeris_wild_pokemon"
ENT.Type = "nextbot"
ENT.PrintName = "Coffre mimic"
ENT.Author = "Aeris"
ENT.Spawnable = false
ENT.AdminOnly = true

function ENT:SetupDataTables()
	BaseClass.SetupDataTables(self)

	self:NetworkVar("Float", 3, "RevealAt")
	self:NetworkVar("Bool", 0, "Fleeing")
	self:NetworkVar("Entity", 0, "Opener")
	self:NetworkVar("String", 1, "BoxModel")
	self:NetworkVar("Int", 3, "BoxRarity")
end

function ENT:IsRevealing()
	return CurTime() < self:GetRevealAt() + Aeris.Chest.Config.Mimic.RevealDuration
end

function ENT:IsFighting()
	return self:IsStanding() and not self:GetFleeing() and not self:IsRevealing()
end

