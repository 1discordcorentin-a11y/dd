-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/grondogue.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "grondogue"
POKEMON.name = "Grondogue"
POKEMON.model = "models/aeris/pokemon/grondogue/grondogue.mdl"
POKEMON.description = "Pas de description disponible."
POKEMON.tall = 0.5
POKEMON.weight = 16.0
POKEMON.hp = 130
POKEMON.type = "dark"
POKEMON.species = "Jeunot"
POKEMON.defenses = {
    ["fight"] = false,
    ["insect"] = false,
    ["fairy"] = false,
    ["psychic"] = true,
    ["dark"] = true,
    ["ghost"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

