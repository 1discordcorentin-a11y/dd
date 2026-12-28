-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/muplodocus.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "muplodocus"
POKEMON.name = "Muplodocus"
POKEMON.model = "models/aeris/swsh/muplodocus.mdl"
POKEMON.description = "Ce Pokémon Dragon peu farouche aime faire la fête à son Dresseur adoré, le couvrant au passage de sa bave collante."
POKEMON.tall = 2.0
POKEMON.weight = 150.5
POKEMON.hp = 145
POKEMON.type = "dragon"
POKEMON.species = "Pokémon Dragon"
POKEMON.defenses = {
    ["ice"] = false,
    ["dragon"] = false,
    ["fairy"] = false,
    ["plant"] = true,
    ["water"] = true,
    ["fire"] = true,
    ["electrik"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

