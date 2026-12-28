-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/amonistar.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "amonistar"
POKEMON.name = "Amonistar"
POKEMON.model = "models/aeris/pokemon/amonistar/amonistar.mdl"
POKEMON.description = "On pense que ce Pokémon a disparu parce que sa coquille en spirale était devenue trop grosse."
POKEMON.tall = 1.0
POKEMON.weight = 35.0
POKEMON.hp = 135
POKEMON.type = {"rock", "water"}
POKEMON.species = "Pokémon Spirale"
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

