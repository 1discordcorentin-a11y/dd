-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/simularbre.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "simularbre"
POKEMON.name = "Simularbre"
POKEMON.model = "models/aeris/swsh/simularbre.mdl"
POKEMON.description = "Il prend l’apparence d’un arbre pour éviter les attaques, mais il déteste l’eau et fuit la pluie."
POKEMON.tall = 1.2
POKEMON.weight = 38.0
POKEMON.hp = 135
POKEMON.type = "rock"
POKEMON.species = "Pokémon Imitation"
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

