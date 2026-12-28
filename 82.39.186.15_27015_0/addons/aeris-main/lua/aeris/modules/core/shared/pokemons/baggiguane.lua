-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/baggiguane.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "baggiguane"
POKEMON.name = "Baggiguane"
POKEMON.model = "models/aeris/swsh/baggiguane.mdl"
POKEMON.description = "Il remonte sa peau jusqu’à son cou pour se protéger. Elle a une constitution élastique qui absorbe les coups."
POKEMON.tall = 0.6
POKEMON.weight = 11.8
POKEMON.hp = 125
POKEMON.type = {"dark", "fight"}
POKEMON.species = "Pokémon Mue"
POKEMON.defenses = {
    ["fight"] = false,
    ["air"] = false,
    ["fairy"] = false,
    ["psychic"] = true,
    ["dark"] = true,
    ["rock"] = true,
    ["ghost"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

