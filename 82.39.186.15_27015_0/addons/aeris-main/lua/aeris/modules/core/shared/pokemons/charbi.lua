-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/charbi.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "charbi"
POKEMON.name = "Charbi"
POKEMON.model = "models/aeris/swsh/charbi.mdl"
POKEMON.description = "On l’a découvert dans une mine il y a 400 ans. Son corps est presque entièrement composé d’une substance identique au charbon."
POKEMON.tall = 0.3
POKEMON.weight = 12.0
POKEMON.hp = 115
POKEMON.type = "rock"
POKEMON.species = "Pokémon Charbon"
POKEMON.defenses = {
    ["fight"] = false,
    ["water"] = false,
    ["ground"] = false,
    ["steel"] = false,
    ["neutral"] = true,
    ["poison"] = true,
    ["air"] = true,
    ["fire"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

