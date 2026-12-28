-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/blizzeval.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "blizzeval"
POKEMON.name = "Blizzeval"
POKEMON.model = "models/aeris/pokemon/blizzeval/blizzeval.mdl"
POKEMON.description = "Violent au point de s’emparer de tout ce qu’il désire par la force, ce Pokémon est capable de libérer un puissant air glacial de ses sabots."
POKEMON.tall = 2.2
POKEMON.weight = 800.0
POKEMON.hp = 150
POKEMON.type = "ice"
POKEMON.species = "Pokémon Cheval Rétif"
POKEMON.defenses = {
    ["fight"] = false,
    ["steel"] = false,
    ["fire"] = false,
    ["rock"] = false,
    ["ice"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

