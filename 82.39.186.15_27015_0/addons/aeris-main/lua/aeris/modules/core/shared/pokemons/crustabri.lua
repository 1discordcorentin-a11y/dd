-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/crustabri.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "crustabri"
POKEMON.name = "Crustabri"
POKEMON.model = "models/aeris/swsh/crustabri.mdl"
POKEMON.description = "Il se défend en fermant sa coquille et projette des piquants qui repoussent ses agresseurs."
POKEMON.tall = 1.5
POKEMON.weight = 132.5
POKEMON.hp = 125
POKEMON.type = {"water", "ice"}
POKEMON.species = "Pokémon Bivalve"
POKEMON.defenses = {
    ["plant"] = false,
    ["fight"] = false,
    ["electrik"] = false,
    ["rock"] = false,
    ["ice"] = true,
    ["water"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

