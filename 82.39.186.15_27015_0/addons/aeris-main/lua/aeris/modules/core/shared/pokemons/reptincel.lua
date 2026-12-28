-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/reptincel.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "reptincel"
POKEMON.name = "Reptincel"
POKEMON.model = "models/aeris/swsh/reptincel.mdl"
POKEMON.description = "La nuit, la queue ardente du Reptincel brille comme une étoile dans son repaire montagneux."
POKEMON.tall = 1.1
POKEMON.weight = 19.0
POKEMON.hp = 129
POKEMON.type = "fire"
POKEMON.species = "Pokémon Flamme"
POKEMON.defenses = {
    ["water"] = false,
    ["ground"] = false,
    ["rock"] = false,
    ["fairy"] = true,
    ["ice"] = true,
    ["insect"] = true,
    ["fire"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

