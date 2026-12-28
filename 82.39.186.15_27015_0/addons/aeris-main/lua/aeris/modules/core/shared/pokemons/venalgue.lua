-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/venalgue.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "venalgue"
POKEMON.name = "Venalgue"
POKEMON.model = "models/aeris/pokemon/venalgue/venalgue.mdl"
POKEMON.description = "Il se cache parmi les algues en décomposition pour mieux approcher ses proies, qu’il achève en les aspergeant de poison."
POKEMON.tall = 0.5
POKEMON.weight = 7.3
POKEMON.hp = 125
POKEMON.type = {"poison", "water"}
POKEMON.species = "Pokémon Simulalgue"
POKEMON.defenses = {
    ["electrik"] = false,
    ["psychic"] = false,
    ["ground"] = false,
    ["poison"] = true,
    ["fairy"] = true,
    ["fight"] = true,
    ["water"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

