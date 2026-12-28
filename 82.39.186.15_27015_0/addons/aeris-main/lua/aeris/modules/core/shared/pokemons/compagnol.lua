-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/compagnol.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "compagnol"
POKEMON.name = "Compagnol"
POKEMON.model = "models/aeris/pokemon/compagnol/compagnol.mdl"
POKEMON.description = "Pas de description disponible."
POKEMON.tall = 0.3
POKEMON.weight = 1.8
POKEMON.hp = 125
POKEMON.type = "neutral"
POKEMON.species = "Couple"
POKEMON.defenses = {
    ["fight"] = false,
    ["ghost"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

