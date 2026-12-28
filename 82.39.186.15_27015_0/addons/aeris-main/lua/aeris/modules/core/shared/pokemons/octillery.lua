-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/octillery.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "octillery"
POKEMON.name = "Octillery"
POKEMON.model = "models/aeris/swsh/octillery.mdl"
POKEMON.description = "Il adore se cacher dans les fissures de la roche. Il crache parfois de l’encre sur ses proies."
POKEMON.tall = 0.9
POKEMON.weight = 28.5
POKEMON.hp = 138
POKEMON.type = "water"
POKEMON.species = "Pokémon Jet"
POKEMON.defenses = {
    ["electrik"] = false,
    ["plant"] = false,
    ["ice"] = true,
    ["fire"] = true,
    ["water"] = true,
    ["steel"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

