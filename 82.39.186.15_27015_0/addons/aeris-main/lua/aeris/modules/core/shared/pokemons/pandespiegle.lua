-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/pandespiegle.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "pandespiegle"
POKEMON.name = "Pandespiègle"
POKEMON.model = "models/aeris/swsh/pandespiegle.mdl"
POKEMON.description = "Il fait de son mieux pour avoir un air patibulaire, mais il sourit béatement dès qu’on lui caresse la tête."
POKEMON.tall = 0.6
POKEMON.weight = 8.0
POKEMON.hp = 134
POKEMON.type = "fight"
POKEMON.species = "Pokémon Garnement"
POKEMON.defenses = {
    ["psychic"] = false,
    ["air"] = false,
    ["fairy"] = false,
    ["insect"] = true,
    ["dark"] = true,
    ["rock"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

