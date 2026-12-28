-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/golgopathe.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "golgopathe"
POKEMON.name = "Golgopathe"
POKEMON.model = "models/aeris/swsh/golgopathe.mdl"
POKEMON.description = "Après évolution, les deux Opermine laissent place à sept créatures qui ont la puissance cumulée de sept Opermine."
POKEMON.tall = 1.3
POKEMON.weight = 96.0
POKEMON.hp = 136
POKEMON.type = {"rock", "water"}
POKEMON.species = "Pokémon Assemblage"
POKEMON.defenses = {
    ["fight"] = false,
    ["electrik"] = false,
    ["ground"] = false,
    ["plant"] = false,
    ["neutral"] = true,
    ["poison"] = true,
    ["ice"] = true,
    ["air"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

