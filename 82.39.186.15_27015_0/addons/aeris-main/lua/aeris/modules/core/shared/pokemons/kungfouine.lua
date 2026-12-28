-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/kungfouine.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "kungfouine"
POKEMON.name = "Kungfouine"
POKEMON.model = "models/aeris/pokemon/kungfouine/kungfouine.mdl"
POKEMON.description = "Il découpe ses ennemis avec ses griffes acérées et les terrasse avec ses enchaînements de coups hyper fluides."
POKEMON.tall = 0.9
POKEMON.weight = 20.0
POKEMON.hp = 122
POKEMON.type = "fight"
POKEMON.species = "Pokémon Art Martial"
POKEMON.defenses = {
    ["psychic"] = false,
    ["air"] = false,
    ["fairy"] = false,
    ["insect"] = true,
    ["dark"] = true,
    ["rock"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

