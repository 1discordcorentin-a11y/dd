-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/cradopaud.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "cradopaud"
POKEMON.name = "Cradopaud"
POKEMON.model = "models/aeris/swsh/cradopaud.mdl"
POKEMON.description = "Son instinct de survie le pousse à ne pas se battre dans les règles. C’est une mascotte populaire."
POKEMON.tall = 0.7
POKEMON.weight = 23.0
POKEMON.hp = 124
POKEMON.type = {"poison", "fight"}
POKEMON.species = "Pokémon Toxique"
POKEMON.defenses = {
    ["air"] = false,
    ["psychic"] = false,
    ["ground"] = false,
    ["poison"] = true,
    ["dark"] = true,
    ["fight"] = true,
    ["insect"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

