-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/karaclee.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "karaclee"
POKEMON.name = "Karaclée"
POKEMON.model = "models/aeris/swsh/karaclee.mdl"
POKEMON.description = "Dans les montagnes où il s’entraîne, on peut l’entendre donner des coups de poing aux rochers et aux grands arbres."
POKEMON.tall = 1.4
POKEMON.weight = 51.0
POKEMON.hp = 138
POKEMON.type = "fight"
POKEMON.species = "Pokémon Karaté"
POKEMON.defenses = {
    ["psychic"] = false,
    ["air"] = false,
    ["fairy"] = false,
    ["insect"] = true,
    ["dark"] = true,
    ["rock"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

