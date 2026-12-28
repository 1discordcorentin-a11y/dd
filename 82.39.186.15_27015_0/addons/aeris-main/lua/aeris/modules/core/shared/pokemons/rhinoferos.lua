-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/rhinoferos.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "rhinoferos"
POKEMON.name = "Rhinoféros"
POKEMON.model = "models/aeris/swsh/rhinoferos.mdl"
POKEMON.description = "La station debout a libéré ses pattes avant et l’a rendu plus intelligent, mais il est distrait."
POKEMON.tall = 1.9
POKEMON.weight = 120.0
POKEMON.hp = 152
POKEMON.type = {"ground", "rock"}
POKEMON.species = "Pokémon Perceur"
POKEMON.defenses = {
    ["ice"] = false,
    ["water"] = false,
    ["fight"] = false,
    ["ground"] = false,
    ["electrik"] = true,
    ["poison"] = true,
    ["neutral"] = true,
    ["air"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

