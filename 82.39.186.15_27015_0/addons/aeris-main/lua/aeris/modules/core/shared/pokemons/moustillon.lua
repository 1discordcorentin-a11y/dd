-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/moustillon.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "moustillon"
POKEMON.name = "Moustillon"
POKEMON.model = "models/aeris/pokemon/moustillon/moustillon.mdl"
POKEMON.description = "Il combat avec le coupillage de son ventre. Il peut parer un assaut et immédiatement contre-attaquer."
POKEMON.tall = 0.5
POKEMON.weight = 5.9
POKEMON.hp = 128
POKEMON.type = "water"
POKEMON.species = "Pokémon Loutre"
POKEMON.defenses = {
    ["plant"] = false,
    ["electrik"] = false,
    ["steel"] = true,
    ["water"] = true,
    ["ice"] = true,
    ["fire"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

