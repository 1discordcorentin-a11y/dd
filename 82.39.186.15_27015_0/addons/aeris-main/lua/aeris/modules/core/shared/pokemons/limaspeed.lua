-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/limaspeed.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "limaspeed"
POKEMON.name = "Limaspeed"
POKEMON.model = "models/aeris/swsh/limaspeed.mdl"
POKEMON.description = "Quand son corps s’assèche, il faiblit. Il s’en prémunit en s’enroulant dans plusieurs couches d’une fine muqueuse."
POKEMON.tall = 0.8
POKEMON.weight = 25.3
POKEMON.hp = 140
POKEMON.type = "insect"
POKEMON.species = "Pokémon Exuviateur"
POKEMON.defenses = {
    ["fire"] = false,
    ["air"] = false,
    ["rock"] = false,
    ["fight"] = true,
    ["ground"] = true,
    ["plant"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

