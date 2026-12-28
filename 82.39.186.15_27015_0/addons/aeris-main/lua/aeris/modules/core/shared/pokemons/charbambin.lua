-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/charbambin.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "charbambin"
POKEMON.name = "Charbambin"
POKEMON.model = "models/aeris/pokemon/charbambin/charbambin.mdl"
POKEMON.description = "Pas de description disponible."
POKEMON.tall = 0.6
POKEMON.weight = 10.5
POKEMON.hp = 120
POKEMON.type = "fire"
POKEMON.species = "Enfant Feu"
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

