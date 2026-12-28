-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/polagriffe.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "polagriffe"
POKEMON.name = "Polagriffe"
POKEMON.model = "models/aeris/swsh/polagriffe.mdl"
POKEMON.description = "Il fait lui-même geler son haleine. Il est bon nageur et sillonne les mers du nord à la recherche de ses proies."
POKEMON.tall = 2.6
POKEMON.weight = 260.0
POKEMON.hp = 148
POKEMON.type = "ice"
POKEMON.species = "Pokémon Congelé"
POKEMON.defenses = {
    ["fight"] = false,
    ["steel"] = false,
    ["fire"] = false,
    ["rock"] = false,
    ["ice"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

