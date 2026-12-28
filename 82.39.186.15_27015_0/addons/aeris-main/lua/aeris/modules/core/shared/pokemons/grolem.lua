-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/grolem.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "grolem"
POKEMON.name = "Grolem"
POKEMON.model = "models/aeris/pokemon/grolem/grolem.mdl"
POKEMON.description = "Aucun explosif ne pourrait entamer sa carapace de pierre. Il mue une fois par an."
POKEMON.tall = 1.4
POKEMON.weight = 300.0
POKEMON.hp = 140
POKEMON.type = {"rock", "ground"}
POKEMON.species = "Pokémon Titanesque"
POKEMON.defenses = {
    ["fight"] = false,
    ["water"] = false,
    ["ice"] = false,
    ["ground"] = false,
    ["electrik"] = true,
    ["neutral"] = true,
    ["poison"] = true,
    ["air"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

