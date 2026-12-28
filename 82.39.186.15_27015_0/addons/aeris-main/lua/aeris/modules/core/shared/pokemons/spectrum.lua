-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/spectrum.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "spectrum"
POKEMON.name = "Spectrum"
POKEMON.model = "models/aeris/swsh/spectrum.mdl"
POKEMON.description = "Il adore se tapir dans l’ombre et faire frissonner ses proies en leur touchant l’épaule."
POKEMON.tall = 1.6
POKEMON.weight = 0.1
POKEMON.hp = 122
POKEMON.type = {"ghost", "poison"}
POKEMON.species = "Pokémon Gaz"
POKEMON.defenses = {
    ["ground"] = false,
    ["psychic"] = false,
    ["dark"] = false,
    ["ghost"] = false,
    ["fight"] = true,
    ["neutral"] = true,
    ["plant"] = true,
    ["poison"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

