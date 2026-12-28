-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/scarabrute.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "scarabrute"
POKEMON.name = "Scarabrute"
POKEMON.model = "models/aeris/pokemon/scarabrute/scarabrute.mdl"
POKEMON.description = "Il serre les proies dans ses pinces pour les trancher en deux. S’il n’y arrive pas, il les jette au loin."
POKEMON.tall = 1.5
POKEMON.weight = 55.0
POKEMON.hp = 132
POKEMON.type = "insect"
POKEMON.species = "Pokémon Scarabée"
POKEMON.defenses = {
    ["fire"] = false,
    ["air"] = false,
    ["rock"] = false,
    ["fight"] = true,
    ["ground"] = true,
    ["plant"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

