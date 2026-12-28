-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/fantominus.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "fantominus"
POKEMON.name = "Fantominus"
POKEMON.model = "models/aeris/swsh/fantominus.mdl"
POKEMON.description = "Son corps composé de gaz toxique pourrait asphyxier n’importe qui en quelques secondes."
POKEMON.tall = 1.3
POKEMON.weight = 0.1
POKEMON.hp = 115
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

