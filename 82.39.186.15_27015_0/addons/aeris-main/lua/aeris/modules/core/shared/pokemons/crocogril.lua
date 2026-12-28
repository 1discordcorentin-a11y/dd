-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/crocogril.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "crocogril"
POKEMON.name = "Crocogril"
POKEMON.model = "models/aeris/pokemon/crocogril/crocogril.mdl"
POKEMON.description = "Pas de description disponible."
POKEMON.tall = 1.0
POKEMON.weight = 30.7
POKEMON.hp = 140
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

