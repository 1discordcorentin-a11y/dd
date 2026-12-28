-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/noacier.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "noacier"
POKEMON.name = "Noacier"
POKEMON.model = "models/aeris/swsh/noacier.mdl"
POKEMON.description = "Il combat avec ses trois tentacules épineux. Un coup de ses épines d’acier peut briser en deux de gros rochers."
POKEMON.tall = 1.0
POKEMON.weight = 110.0
POKEMON.hp = 137
POKEMON.type = {"plant", "steel"}
POKEMON.species = "Pokémon Boule Épine"
POKEMON.defenses = {
    ["fight"] = false,
    ["fire"] = false,
    ["poison"] = true,
    ["neutral"] = true,
    ["psychic"] = true,
    ["fairy"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

