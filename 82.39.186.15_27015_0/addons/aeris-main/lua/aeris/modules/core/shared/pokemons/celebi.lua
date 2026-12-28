-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/celebi.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "celebi"
POKEMON.name = "Celebi"
POKEMON.model = "models/aeris/swsh/celebi.mdl"
POKEMON.description = "Il a le pouvoir de voyager dans le temps. Cependant, on dit qu’il n’apparaît qu’en temps de paix."
POKEMON.tall = 0.6
POKEMON.weight = 5.0
POKEMON.hp = 150
POKEMON.type = {"psychic", "plant"}
POKEMON.species = "Pokémon Temporel"
POKEMON.defenses = {
    ["air"] = false,
    ["ghost"] = false,
    ["ice"] = false,
    ["poison"] = false,
    ["ground"] = true,
    ["psychic"] = true,
    ["fight"] = true,
    ["electrik"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

