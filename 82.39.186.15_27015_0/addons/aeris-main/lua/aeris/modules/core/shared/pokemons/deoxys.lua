-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/deoxys.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "deoxys"
POKEMON.name = "Deoxys"
POKEMON.model = "models/aeris/pokemon/deoxys/deoxys.mdl"
POKEMON.description = "Il vient d’un virus extraterrestre arrivé avec une météorite et ayant subi une mutation génétique."
POKEMON.tall = 1.7
POKEMON.weight = 60.8
POKEMON.hp = 125
POKEMON.type = "psychic"
POKEMON.species = "Pokémon ADN"
POKEMON.defenses = {
    ["ghost"] = false,
    ["dark"] = false,
    ["insect"] = false,
    ["fight"] = true,
    ["psychic"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

