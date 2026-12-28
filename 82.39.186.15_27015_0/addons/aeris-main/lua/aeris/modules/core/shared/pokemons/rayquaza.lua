-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/rayquaza.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "rayquaza"
POKEMON.name = "Rayquaza"
POKEMON.model = "models/aeris/pokemon/rayquaza/rayquaza.mdl"
POKEMON.description = "Il vit dans la couche d’ozone, au dessus des nuages. Il est invisible depuis le sol."
POKEMON.tall = 7.0
POKEMON.weight = 206.5
POKEMON.hp = 152
POKEMON.type = {"dragon", "air"}
POKEMON.species = "Pokémon Cieux"
POKEMON.defenses = {
    ["ice"] = false,
    ["dragon"] = false,
    ["fairy"] = false,
    ["rock"] = false,
    ["ground"] = true,
    ["fight"] = true,
    ["insect"] = true,
    ["fire"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

