-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/tarpaud.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "tarpaud"
POKEMON.name = "Tarpaud"
POKEMON.model = "models/aeris/pokemon/tarpaud/tarpaud.mdl"
POKEMON.description = "Il rassemble ses pairs pour les commander. Il utilise son cri pour diriger Ptitard."
POKEMON.tall = 1.1
POKEMON.weight = 33.9
POKEMON.hp = 145
POKEMON.type = "water"
POKEMON.species = "Pokémon Grenouille"
POKEMON.defenses = {
    ["plant"] = false,
    ["electrik"] = false,
    ["steel"] = true,
    ["water"] = true,
    ["ice"] = true,
    ["fire"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

