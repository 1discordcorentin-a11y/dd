-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/magearna.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "magearna"
POKEMON.name = "Magearna"
POKEMON.model = "models/aeris/pokemon/magearna/magearna.mdl"
POKEMON.description = "Ce Pokémon a été créé de toutes pièces il y a 500 ans. Il comprend ce qu’on lui dit, mais il n’est pas doué de parole."
POKEMON.tall = 1.0
POKEMON.weight = 80.5
POKEMON.hp = 140
POKEMON.type = {"steel", "fairy"}
POKEMON.species = "Pokémon Artificiel"
POKEMON.defenses = {
    ["fire"] = false,
    ["ground"] = false,
    ["dragon"] = true,
    ["poison"] = true,
    ["air"] = true,
    ["ice"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

