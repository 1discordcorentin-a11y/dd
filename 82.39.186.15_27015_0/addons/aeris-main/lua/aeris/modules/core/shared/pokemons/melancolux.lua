-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/melancolux.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "melancolux"
POKEMON.name = "Mélancolux"
POKEMON.model = "models/aeris/swsh/melancolux.mdl"
POKEMON.description = "Un Pokémon craint pour être de mauvais augure. Il erre dans les villes à la recherche d’âmes de défunts."
POKEMON.tall = 0.6
POKEMON.weight = 13.0
POKEMON.hp = 130
POKEMON.type = {"ghost", "fire"}
POKEMON.species = "Pokémon Lampe"
POKEMON.defenses = {
    ["dark"] = false,
    ["water"] = false,
    ["ground"] = false,
    ["rock"] = false,
    ["fight"] = true,
    ["neutral"] = true,
    ["poison"] = true,
    ["fairy"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

