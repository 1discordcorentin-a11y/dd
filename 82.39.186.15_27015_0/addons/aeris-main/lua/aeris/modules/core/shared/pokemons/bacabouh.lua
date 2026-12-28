-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/bacabouh.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "bacabouh"
POKEMON.name = "Bacabouh"
POKEMON.model = "models/aeris/pokemon/bacabouh/bacabouh.mdl"
POKEMON.description = "Ce Pokémon est né de la rancœur d’un voyageur mort dans l’indifférence, laquelle s’est incarnée dans un pâté de sable."
POKEMON.tall = 0.5
POKEMON.weight = 70.0
POKEMON.hp = 128
POKEMON.type = {"ghost", "ground"}
POKEMON.species = "Pokémon Pâtéd’Sable"
POKEMON.defenses = {
    ["dark"] = false,
    ["ice"] = false,
    ["water"] = false,
    ["plant"] = false,
    ["fight"] = true,
    ["neutral"] = true,
    ["electrik"] = true,
    ["poison"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

