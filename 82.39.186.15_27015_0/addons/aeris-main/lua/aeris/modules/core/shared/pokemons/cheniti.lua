-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/cheniti.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "cheniti"
POKEMON.name = "Cheniti"
POKEMON.model = "models/aeris/pokemon/cheniti/cheniti.mdl"
POKEMON.description = "Nul ne sait comment il y parvient, mais il arrive toujours à se former une cape, où qu’il soit."
POKEMON.tall = 0.2
POKEMON.weight = 3.4
POKEMON.hp = 120
POKEMON.type = "insect"
POKEMON.species = "Pokémon Ver Caché"
POKEMON.defenses = {
    ["fire"] = false,
    ["air"] = false,
    ["rock"] = false,
    ["fight"] = true,
    ["ground"] = true,
    ["plant"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

