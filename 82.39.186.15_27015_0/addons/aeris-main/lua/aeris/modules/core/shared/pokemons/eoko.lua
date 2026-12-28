-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/eoko.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "eoko"
POKEMON.name = "Éoko"
POKEMON.model = "models/aeris/pokemon/eoko/eoko.mdl"
POKEMON.description = "Ses cris se répercutent dans son corps creux avant d’exploser en notes mélodieuses et saisissantes."
POKEMON.tall = 0.6
POKEMON.weight = 1.0
POKEMON.hp = 138
POKEMON.type = "psychic"
POKEMON.species = "Pokémon Carillon"
POKEMON.defenses = {
    ["insect"] = false,
    ["dark"] = false,
    ["ghost"] = false,
    ["fight"] = true,
    ["psychic"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

