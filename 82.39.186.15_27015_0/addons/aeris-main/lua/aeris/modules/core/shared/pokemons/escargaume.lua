-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/escargaume.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "escargaume"
POKEMON.name = "Escargaume"
POKEMON.model = "models/aeris/swsh/escargaume.mdl"
POKEMON.description = "Quand on l’attaque, il referme sa visière pour se défendre, et projette un poison visqueux."
POKEMON.tall = 0.4
POKEMON.weight = 7.7
POKEMON.hp = 125
POKEMON.type = "insect"
POKEMON.species = "Pokémon Escargot"
POKEMON.defenses = {
    ["fire"] = false,
    ["air"] = false,
    ["rock"] = false,
    ["fight"] = true,
    ["ground"] = true,
    ["plant"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

