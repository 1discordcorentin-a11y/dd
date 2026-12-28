-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/lamperoie.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "lamperoie"
POKEMON.name = "Lampéroie"
POKEMON.model = "models/aeris/pokemon/lamperoie/lamperoie.mdl"
POKEMON.description = "Ses taches rondes émettent de l’électricité. Il s’enroule autour de ses proies et les électrocute."
POKEMON.tall = 1.2
POKEMON.weight = 22.0
POKEMON.hp = 132
POKEMON.type = "electrik"
POKEMON.species = "Pokémon Électrophore"
POKEMON.defenses = {
    ["ground"] = false,
    ["steel"] = true,
    ["electrik"] = true,
    ["air"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

