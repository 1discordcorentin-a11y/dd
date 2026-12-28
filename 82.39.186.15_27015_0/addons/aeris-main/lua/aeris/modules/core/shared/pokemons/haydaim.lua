-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/haydaim.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "haydaim"
POKEMON.name = "Haydaim"
POKEMON.model = "models/aeris/pokemon/haydaim/haydaim.mdl"
POKEMON.description = "Il change d’habitat selon les saisons. Les gens constatent le passage des saisons en regardant ses ramures."
POKEMON.tall = 1.9
POKEMON.weight = 92.5
POKEMON.hp = 140
POKEMON.type = {"neutral", "plant"}
POKEMON.species = "Pokémon Saison"
POKEMON.defenses = {
    ["poison"] = false,
    ["fight"] = false,
    ["ice"] = false,
    ["insect"] = false,
    ["ghost"] = true,
    ["plant"] = true,
    ["water"] = true,
    ["ground"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

