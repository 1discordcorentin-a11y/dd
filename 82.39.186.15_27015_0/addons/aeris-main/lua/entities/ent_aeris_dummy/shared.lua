-- oink.industries
-- lua source: addons/aeris-main/lua/entities/ent_aeris_dummy/shared.lua
include("entities/ent_aeris_wild_pokemon/shared.lua")

ENT.Base = "base_anim"
ENT.Type = "anim"
ENT.PrintName = "Mannequin d'entraînement"
ENT.Category = "Aeris"
ENT.AerisDummy = true
ENT.Size = "medium"

function ENT:SetupDataTables() end

function ENT:IsStanding()
	return true
end

ENT.Alive = ENT.IsStanding

function ENT:GetCharacterID()
	return ""
end

function ENT:GetCharacterPokemon()
	return {name = self.PrintName, type = Aeris.Dummy.Config.Types}
end

function ENT:GetAerisPokemonLevel()
	return 1
end

function ENT:Nick()
	return self.PrintName
end

ENT.Name = ENT.Nick

