-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/carapuce.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "carapuce"
POKEMON.name = "Carapuce"
POKEMON.model = "models/aeris/swsh/carapuce.mdl"
POKEMON.description = "Il se réfugie dans sa carapace et réplique en éclaboussant l’ennemi à la première occasion."
POKEMON.tall = 0.5
POKEMON.weight = 9.0
POKEMON.hp = 122
POKEMON.type = "water"
POKEMON.species = "Pokémon Minitortue"
POKEMON.defenses = {
    ["electrik"] = false,
    ["plant"] = false,
    ["ice"] = true,
    ["fire"] = true,
    ["water"] = true,
    ["steel"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

