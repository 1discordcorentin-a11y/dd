-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/fermite.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "fermite"
POKEMON.name = "Fermite"
POKEMON.model = "models/aeris/swsh/fermite.mdl"
POKEMON.description = "Ils portent une armure de fer et se regroupent pour contrer les attaques de leurs prédateurs, les Aflamanoir."
POKEMON.tall = 0.3
POKEMON.weight = 33.0
POKEMON.hp = 129
POKEMON.type = {"insect", "steel"}
POKEMON.species = "Pokémon Fourmi Dure"
POKEMON.defenses = {
    ["fire"] = false,
    ["poison"] = true,
    ["neutral"] = true,
    ["psychic"] = true,
    ["fairy"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

