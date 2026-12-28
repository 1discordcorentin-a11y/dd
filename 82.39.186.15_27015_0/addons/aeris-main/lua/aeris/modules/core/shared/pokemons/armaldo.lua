-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/armaldo.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "armaldo"
POKEMON.name = "Armaldo"
POKEMON.model = "models/aeris/pokemon/armaldo/armaldo.mdl"
POKEMON.description = "Il a gagné la côte après son évolution. Une armure robuste recouvre son corps."
POKEMON.tall = 1.5
POKEMON.weight = 68.2
POKEMON.hp = 138
POKEMON.type = {"rock", "insect"}
POKEMON.species = "Pokémon Blindage"
POKEMON.defenses = {
    ["rock"] = false,
    ["water"] = false,
    ["steel"] = false,
    ["poison"] = true,
    ["neutral"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

