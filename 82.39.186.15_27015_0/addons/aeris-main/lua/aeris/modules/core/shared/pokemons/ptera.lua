-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/ptera.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "ptera"
POKEMON.name = "Ptéra"
POKEMON.model = "models/aeris/pokemon/ptera/ptera.mdl"
POKEMON.description = "Un Pokémon qui arpentait le ciel au temps des dinosaures. Ses crocs sont pareils à des scies."
POKEMON.tall = 1.8
POKEMON.weight = 59.0
POKEMON.hp = 140
POKEMON.type = {"rock", "air"}
POKEMON.species = "Pokémon Fossile"
POKEMON.defenses = {
    ["ice"] = false,
    ["water"] = false,
    ["electrik"] = false,
    ["steel"] = false,
    ["ground"] = true,
    ["neutral"] = true,
    ["poison"] = true,
    ["insect"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

