-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/olivini.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "olivini"
POKEMON.name = "Olivini"
POKEMON.model = "models/aeris/pokemon/olivini/olivini.mdl"
POKEMON.description = "Pas de description disponible."
POKEMON.tall = 0.3
POKEMON.weight = 6.5
POKEMON.hp = 120
POKEMON.type = {"plant", "neutral"}
POKEMON.species = "Olive"
POKEMON.defenses = {
    ["poison"] = false,
    ["ice"] = false,
    ["fight"] = false,
    ["insect"] = false,
    ["ghost"] = true,
    ["plant"] = true,
    ["water"] = true,
    ["ground"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

