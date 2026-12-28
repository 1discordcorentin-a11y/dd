-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/cabriolaine.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "cabriolaine"
POKEMON.name = "Cabriolaine"
POKEMON.model = "models/aeris/pokemon/cabriolaine/cabriolaine.mdl"
POKEMON.description = "Ce Pokémon paisible serait le premier à avoir jamais cohabité avec les humains."
POKEMON.tall = 0.9
POKEMON.weight = 31.0
POKEMON.hp = 133
POKEMON.type = "plant"
POKEMON.species = "Pokémon Monture"
POKEMON.defenses = {
    ["poison"] = false,
    ["ice"] = false,
    ["insect"] = false,
    ["air"] = false,
    ["plant"] = true,
    ["water"] = true,
    ["ground"] = true,
    ["electrik"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

