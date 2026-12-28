-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/zapetrel.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "zapetrel"
POKEMON.name = "Zapétrel"
POKEMON.model = "models/aeris/pokemon/zapetrel/zapetrel.mdl"
POKEMON.description = "Pas de description disponible."
POKEMON.tall = 0.4
POKEMON.weight = 3.6
POKEMON.hp = 120
POKEMON.type = {"electrik", "air"}
POKEMON.species = "Océanite"
POKEMON.defenses = {
    ["ice"] = false,
    ["rock"] = false,
    ["ground"] = true,
    ["fight"] = true,
    ["insect"] = true,
    ["air"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

