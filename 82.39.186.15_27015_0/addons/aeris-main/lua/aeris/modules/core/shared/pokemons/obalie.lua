-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/obalie.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "obalie"
POKEMON.name = "Obalie"
POKEMON.model = "models/aeris/pokemon/obalie/obalie.mdl"
POKEMON.description = "Il gagne la côte en roulant sur les blocs de glace car sa morphologie n’est pas adaptée à la nage."
POKEMON.tall = 0.8
POKEMON.weight = 39.5
POKEMON.hp = 135
POKEMON.type = {"ice", "water"}
POKEMON.species = "Pokémon Clap Clap"
POKEMON.defenses = {
    ["fight"] = false,
    ["rock"] = false,
    ["plant"] = false,
    ["electrik"] = false,
    ["ice"] = true,
    ["water"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

