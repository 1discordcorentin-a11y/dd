-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/cerfrousse.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "cerfrousse"
POKEMON.name = "Cerfrousse"
POKEMON.model = "models/aeris/pokemon/cerfrousse/cerfrousse.mdl"
POKEMON.description = "Quiconque observe ses antennes ressent une sensation étrange, comme si leur centre l’attirait."
POKEMON.tall = 1.4
POKEMON.weight = 71.2
POKEMON.hp = 136
POKEMON.type = "neutral"
POKEMON.species = "Pokémon Maxi Corne"
POKEMON.defenses = {
    ["fight"] = false,
    ["ghost"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

