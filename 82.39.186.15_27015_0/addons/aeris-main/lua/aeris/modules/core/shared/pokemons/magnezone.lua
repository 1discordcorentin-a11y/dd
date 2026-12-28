-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/magnezone.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "magnezone"
POKEMON.name = "Magnézone"
POKEMON.model = "models/aeris/pokemon/magnezone/magnezone.mdl"
POKEMON.description = "Des scientifiques ont essayé de faire évoluer un Magnézone en laboratoire, mais ce fut un échec."
POKEMON.tall = 1.2
POKEMON.weight = 180.0
POKEMON.hp = 135
POKEMON.type = {"electrik", "steel"}
POKEMON.species = "Pokémon Aimant"
POKEMON.defenses = {
    ["fire"] = false,
    ["fight"] = false,
    ["ground"] = false,
    ["poison"] = true,
    ["air"] = true,
    ["ice"] = true,
    ["neutral"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

