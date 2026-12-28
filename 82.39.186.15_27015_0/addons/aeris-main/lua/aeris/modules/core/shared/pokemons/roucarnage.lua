-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/roucarnage.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "roucarnage"
POKEMON.name = "Roucarnage"
POKEMON.model = "models/aeris/pokemon/roucarnage/roucarnage.mdl"
POKEMON.description = "En battant des ailes de toutes ses forces, Roucarnage génère une rafale à en déraciner les arbres."
POKEMON.tall = 1.5
POKEMON.weight = 39.5
POKEMON.hp = 142
POKEMON.type = {"neutral", "air"}
POKEMON.species = "Pokémon Oiseau"
POKEMON.defenses = {
    ["ice"] = false,
    ["electrik"] = false,
    ["rock"] = false,
    ["ground"] = true,
    ["ghost"] = true,
    ["plant"] = true,
    ["insect"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

