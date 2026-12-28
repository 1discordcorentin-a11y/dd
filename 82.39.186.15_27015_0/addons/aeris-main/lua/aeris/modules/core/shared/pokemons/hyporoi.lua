-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/hyporoi.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "hyporoi"
POKEMON.name = "Hyporoi"
POKEMON.model = "models/aeris/pokemon/hyporoi/hyporoi.mdl"
POKEMON.description = "Chacun de ses déplacements provoque des tourbillons. Il vit dans les grottes sous-marines."
POKEMON.tall = 1.8
POKEMON.weight = 152.0
POKEMON.hp = 138
POKEMON.type = {"water", "dragon"}
POKEMON.species = "Pokémon Dragon"
POKEMON.defenses = {
    ["dragon"] = false,
    ["fairy"] = false,
    ["steel"] = true,
    ["water"] = true,
    ["fire"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

