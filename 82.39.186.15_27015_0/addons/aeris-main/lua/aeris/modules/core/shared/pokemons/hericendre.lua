-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/hericendre.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "hericendre"
POKEMON.name = "Héricendre"
POKEMON.model = "models/aeris/pokemon/hericendre/hericendre.mdl"
POKEMON.description = "Ce Pokémon est un grand timide. Les flammes sur son dos s’intensifient lorsqu’il prend peur."
POKEMON.tall = 0.5
POKEMON.weight = 7.9
POKEMON.hp = 120
POKEMON.type = "fire"
POKEMON.species = "Pokémon Souris Feu"
POKEMON.defenses = {
    ["water"] = false,
    ["ground"] = false,
    ["rock"] = false,
    ["fairy"] = true,
    ["ice"] = true,
    ["insect"] = true,
    ["fire"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

