-- oink.industries
-- lua source: addons/aeris-main/lua/entities/ent_aeris_wild_pokemon/shared.lua
ENT.Base = "base_nextbot"
ENT.Type = "nextbot"
ENT.PrintName = "Pokémon sauvage"
ENT.Author = "Aeris"
ENT.Spawnable = false
ENT.AdminOnly = true

ENT.AerisWildPokemon = true

function ENT:SetupDataTables()
	self:NetworkVar("String", 0, "PokemonID")
	self:NetworkVar("Int", 0, "PokemonLevel")
	self:NetworkVar("Int", 1, "CurrentHP")
	self:NetworkVar("Int", 2, "FullHP")
	self:NetworkVar("Int", 4, "LevelCap")
	self:NetworkVar("Float", 0, "FallenAt")
	self:NetworkVar("Float", 1, "RespawnAt")
	self:NetworkVar("Float", 2, "CastAt")
	self:NetworkVar("Vector", 0, "HomePos")
end

function ENT:IsStanding()
	return self:GetRespawnAt() == 0
end

function ENT:GetCharacterType()
	return "pokemon"
end

function ENT:GetCharacterID()
	return self:GetPokemonID()
end

function ENT:GetCharacterPokemon()
	return Aeris.Config.Pokemons[self:GetPokemonID()]
end

function ENT:GetAerisPokemonLevel()
	return self:GetPokemonLevel()
end

function ENT:Nick()
	local tPokemon = self:GetCharacterPokemon()

	return tPokemon and tPokemon.name or "Pokémon sauvage"
end

ENT.Name = ENT.Nick

function ENT:SteamID()
	return "wild_" .. self:EntIndex()
end

ENT.SteamID64 = ENT.SteamID

function ENT:GetAerisIV()
	return 0
end

ENT.GetAerisEV = ENT.GetAerisIV

function ENT:GetAerisNature()
	return ""
end

function ENT:GetShootPos()
	return self:WorldSpaceCenter()
end

function ENT:GetActiveWeapon()
	return NULL
end

function ENT:KeyDown()
	return false
end

local IGNORED_PLAYER_METHODS = {
	"AddBlur",
	"AddDarkZoneEffect",
	"AddWaterOverlay",
	"Animation",
	"Notification",
	"RemoveBlur",
	"RemoveDarkZoneEffect",
	"RemoveWaterOverlay",
	"ResetAnimation",
	"SetEyeAngles",
	"SimulateMovement",
	"StopSimulateMovement",
	"ViewPunch",
	"getKojinWep",
}

for _, sMethod in ipairs(IGNORED_PLAYER_METHODS) do
	ENT[sMethod] = function() end
end

