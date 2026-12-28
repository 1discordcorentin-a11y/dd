-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/olivado.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "olivado"
POKEMON.name = "Olivado"
POKEMON.model = "models/aeris/pokemon/olivado/olivado.mdl"
POKEMON.description = "Pas de description disponible."
POKEMON.tall = 0.6
POKEMON.weight = 11.9
POKEMON.hp = 126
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

