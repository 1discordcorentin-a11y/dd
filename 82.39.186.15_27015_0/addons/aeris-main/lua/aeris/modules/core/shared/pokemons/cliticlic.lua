-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/cliticlic.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "cliticlic"
POKEMON.name = "Cliticlic"
POKEMON.model = "models/aeris/swsh/cliticlic.mdl"
POKEMON.description = "Il accumule rapidement de l’énergie en faisant tourner très vite le rouage qui contient son noyau rouge."
POKEMON.tall = 0.6
POKEMON.weight = 81.0
POKEMON.hp = 130
POKEMON.type = "steel"
POKEMON.species = "Pokémon Engrenage"
POKEMON.defenses = {
    ["fight"] = false,
    ["fire"] = false,
    ["ground"] = false,
    ["poison"] = true,
    ["neutral"] = true,
    ["psychic"] = true,
    ["fairy"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

