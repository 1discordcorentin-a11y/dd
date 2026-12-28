-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/fantyrm.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "fantyrm"
POKEMON.name = "Fantyrm"
POKEMON.model = "models/aeris/swsh/fantyrm.mdl"
POKEMON.description = "Revenu à la vie sous forme de Pokémon Spectre, il erre au-dessus de la mer dans laquelle il vivait autrefois."
POKEMON.tall = 0.5
POKEMON.weight = 2.0
POKEMON.hp = 114
POKEMON.type = {"dragon", "ghost"}
POKEMON.species = "Pokémon Âme Errante"
POKEMON.defenses = {
    ["dark"] = false,
    ["fairy"] = false,
    ["ice"] = false,
    ["dragon"] = false,
    ["fight"] = true,
    ["neutral"] = true,
    ["poison"] = true,
    ["water"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

