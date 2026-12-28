-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/melmetal.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "melmetal"
POKEMON.name = "Melmetal"
POKEMON.model = "models/aeris/swsh/melmetal.mdl"
POKEMON.description = "Autrefois vénéré pour son aptitude à produire du fer, ce Pokémon a mystérieusement ressuscité après 3 000 ans."
POKEMON.tall = 2.5
POKEMON.weight = 800.0
POKEMON.hp = 168
POKEMON.type = "steel"
POKEMON.species = "Pokémon Écrou"
POKEMON.defenses = {
    ["fire"] = false,
    ["fight"] = false,
    ["ground"] = false,
    ["poison"] = true,
    ["air"] = true,
    ["ice"] = true,
    ["neutral"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

