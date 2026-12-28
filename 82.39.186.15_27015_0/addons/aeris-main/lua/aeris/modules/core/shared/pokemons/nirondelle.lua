-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/nirondelle.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "nirondelle"
POKEMON.name = "Nirondelle"
POKEMON.model = "models/aeris/pokemon/nirondelle/nirondelle.mdl"
POKEMON.description = "Ce Pokémon téméraire n’a pas peur d’affronter des ennemis puissants. Il vole en quête de climats chauds."
POKEMON.tall = 0.3
POKEMON.weight = 2.3
POKEMON.hp = 120
POKEMON.type = {"neutral", "air"}
POKEMON.species = "Pokémon Minirondel"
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

