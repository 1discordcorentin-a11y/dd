-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/polichombr.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "polichombr"
POKEMON.name = "Polichombr"
POKEMON.model = "models/aeris/pokemon/polichombr/polichombr.mdl"
POKEMON.description = "Il aime le goût de la vengeance. Ils vivent en rangs sous les gouttières des gens vindicatifs."
POKEMON.tall = 0.6
POKEMON.weight = 2.3
POKEMON.hp = 122
POKEMON.type = "ghost"
POKEMON.species = "Pokémon Poupée"
POKEMON.defenses = {
    ["dark"] = false,
    ["ghost"] = false,
    ["fight"] = true,
    ["neutral"] = true,
    ["poison"] = true,
    ["insect"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

