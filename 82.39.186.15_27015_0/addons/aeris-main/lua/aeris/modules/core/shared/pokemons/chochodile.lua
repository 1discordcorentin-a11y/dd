-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/chochodile.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "chochodile"
POKEMON.name = "Chochodile"
POKEMON.model = "models/aeris/pokemon/chochodile/chochodile.mdl"
POKEMON.description = "Pas de description disponible."
POKEMON.tall = 0.4
POKEMON.weight = 9.8
POKEMON.hp = 134
POKEMON.type = "fire"
POKEMON.species = "Croco Feu"
POKEMON.defenses = {
    ["water"] = false,
    ["ground"] = false,
    ["rock"] = false,
    ["fairy"] = true,
    ["ice"] = true,
    ["insect"] = true,
    ["fire"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

