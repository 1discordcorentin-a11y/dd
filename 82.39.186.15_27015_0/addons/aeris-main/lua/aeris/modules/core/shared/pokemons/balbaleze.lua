-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/balbaleze.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "balbaleze"
POKEMON.name = "Balbalèze"
POKEMON.model = "models/aeris/pokemon/balbaleze/balbaleze.mdl"
POKEMON.description = "Pas de description disponible."
POKEMON.tall = 4.5
POKEMON.weight = 700.0
POKEMON.hp = 185
POKEMON.type = "ice"
POKEMON.species = "Baleinapied"
POKEMON.defenses = {
    ["fight"] = false,
    ["steel"] = false,
    ["fire"] = false,
    ["rock"] = false,
    ["ice"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

