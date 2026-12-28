-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/phione.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "phione"
POKEMON.name = "Phione"
POKEMON.model = "models/aeris/pokemon/phione/phione.mdl"
POKEMON.description = "Ce Pokémon des mers chaudes revient toujours à son lieu de naissance, peu importe la distance."
POKEMON.tall = 0.4
POKEMON.weight = 3.1
POKEMON.hp = 140
POKEMON.type = "water"
POKEMON.species = "Pokémon Dérivenmer"
POKEMON.defenses = {
    ["electrik"] = false,
    ["plant"] = false,
    ["ice"] = true,
    ["fire"] = true,
    ["water"] = true,
    ["steel"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

