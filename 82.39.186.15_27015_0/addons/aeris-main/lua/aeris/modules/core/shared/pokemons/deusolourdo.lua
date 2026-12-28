-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/deusolourdo.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "deusolourdo"
POKEMON.name = "Deusolourdo"
POKEMON.model = "models/aeris/pokemon/deusolourdo/deusolourdo.mdl"
POKEMON.description = "Pas de description disponible."
POKEMON.tall = 3.6
POKEMON.weight = 39.2
POKEMON.hp = 162
POKEMON.type = "neutral"
POKEMON.species = "Serpent"
POKEMON.defenses = {
    ["fight"] = false,
    ["ghost"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

