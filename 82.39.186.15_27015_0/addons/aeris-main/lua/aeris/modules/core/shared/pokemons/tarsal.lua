-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/tarsal.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "tarsal"
POKEMON.name = "Tarsal"
POKEMON.model = "models/aeris/swsh/tarsal.mdl"
POKEMON.description = "Quand ses cornes captent les ondes positives d’un Pokémon ou d’un humain, son corps se réchauffe."
POKEMON.tall = 0.4
POKEMON.weight = 6.6
POKEMON.hp = 114
POKEMON.type = {"psychic", "fairy"}
POKEMON.species = "Pokémon Sentiment"
POKEMON.defenses = {
    ["steel"] = false,
    ["poison"] = false,
    ["ghost"] = false,
    ["dragon"] = true,
    ["fight"] = true,
    ["psychic"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

