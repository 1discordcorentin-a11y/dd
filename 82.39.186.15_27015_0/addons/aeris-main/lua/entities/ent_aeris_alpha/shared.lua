-- oink.industries
-- lua source: addons/aeris-main/lua/entities/ent_aeris_alpha/shared.lua
local BaseClass = baseclass.Get("ent_aeris_boss")

ENT.Base = "ent_aeris_boss"
ENT.Type = "nextbot"
ENT.PrintName = "Pokémon Alpha"
ENT.Author = "Aeris"
ENT.Spawnable = false
ENT.AdminOnly = true

function ENT:SetupDataTables()
	BaseClass.SetupDataTables(self)

	self:NetworkVar("Float", 6, "BornAt")
end

function ENT:Nick()
	local tPokemon = self:GetCharacterPokemon()

	return (tPokemon and tPokemon.name or "Pokémon") .. " Alpha"
end

ENT.Name = ENT.Nick

