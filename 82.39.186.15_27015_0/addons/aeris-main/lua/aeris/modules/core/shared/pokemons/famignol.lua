-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/famignol.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "famignol"
POKEMON.name = "Famignol"
POKEMON.model = "models/aeris/pokemon/famignol/famignol.mdl"
POKEMON.description = "Pas de description disponible."
POKEMON.tall = 0.3
POKEMON.weight = 2.8
POKEMON.hp = 137
POKEMON.type = "neutral"
POKEMON.species = "Famille"
POKEMON.defenses = {
    ["fight"] = false,
    ["ghost"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

