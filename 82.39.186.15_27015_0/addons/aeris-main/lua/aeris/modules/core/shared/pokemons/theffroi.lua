-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/theffroi.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "theffroi"
POKEMON.name = "Théffroi"
POKEMON.model = "models/aeris/swsh/theffroi.mdl"
POKEMON.description = "On raconte que ce Pokémon est né lorsqu’une âme esseulée a plongé dans un reste de thé noir froid."
POKEMON.tall = 0.1
POKEMON.weight = 0.2
POKEMON.hp = 120
POKEMON.type = "ghost"
POKEMON.species = "Pokémon Thé Noir"
POKEMON.defenses = {
    ["dark"] = false,
    ["ghost"] = false,
    ["fight"] = true,
    ["neutral"] = true,
    ["poison"] = true,
    ["insect"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

