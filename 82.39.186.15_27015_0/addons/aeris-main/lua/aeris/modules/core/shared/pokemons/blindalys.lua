-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/blindalys.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "blindalys"
POKEMON.name = "Blindalys"
POKEMON.model = "models/aeris/pokemon/blindalys/blindalys.mdl"
POKEMON.description = "Rancunier, il n’oublie aucune des attaques subies dans le cocon et se venge une fois qu’il a évolué."
POKEMON.tall = 0.7
POKEMON.weight = 11.5
POKEMON.hp = 125
POKEMON.type = "insect"
POKEMON.species = "Pokémon Cocon"
POKEMON.defenses = {
    ["fire"] = false,
    ["air"] = false,
    ["rock"] = false,
    ["fight"] = true,
    ["ground"] = true,
    ["plant"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

