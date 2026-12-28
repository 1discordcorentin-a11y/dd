-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/taupikeau.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "taupikeau"
POKEMON.name = "Taupikeau"
POKEMON.model = "models/aeris/pokemon/taupikeau/taupikeau.mdl"
POKEMON.description = "Pas de description disponible."
POKEMON.tall = 1.2
POKEMON.weight = 1.8
POKEMON.hp = 105
POKEMON.type = "water"
POKEMON.species = "Congre"
POKEMON.defenses = {
    ["plant"] = false,
    ["electrik"] = false,
    ["steel"] = true,
    ["water"] = true,
    ["ice"] = true,
    ["fire"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

