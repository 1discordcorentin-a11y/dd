-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/malvalame.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "malvalame"
POKEMON.name = "Malvalame"
POKEMON.model = "models/aeris/pokemon/malvalame/malvalame.mdl"
POKEMON.description = "Pas de description disponible."
POKEMON.tall = 1.6
POKEMON.weight = 62.0
POKEMON.hp = 138
POKEMON.type = {"fire", "ghost"}
POKEMON.species = "Feu Bretteur"
POKEMON.defenses = {
    ["dark"] = false,
    ["water"] = false,
    ["ground"] = false,
    ["rock"] = false,
    ["fight"] = true,
    ["neutral"] = true,
    ["poison"] = true,
    ["fairy"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

