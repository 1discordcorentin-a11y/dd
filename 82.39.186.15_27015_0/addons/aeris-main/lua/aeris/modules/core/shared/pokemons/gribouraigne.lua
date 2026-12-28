-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/gribouraigne.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "gribouraigne"
POKEMON.name = "Gribouraigne"
POKEMON.model = "models/aeris/pokemon/gribouraigne/gribouraigne.mdl"
POKEMON.description = "Pas de description disponible."
POKEMON.tall = 0.2
POKEMON.weight = 0.7
POKEMON.hp = 120
POKEMON.type = {"poison", "neutral"}
POKEMON.species = "Souris Venin"
POKEMON.defenses = {
    ["psychic"] = false,
    ["ground"] = false,
    ["ghost"] = true,
    ["plant"] = true,
    ["poison"] = true,
    ["insect"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

