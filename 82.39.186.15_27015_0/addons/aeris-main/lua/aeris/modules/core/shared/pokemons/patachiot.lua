-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/patachiot.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "patachiot"
POKEMON.name = "Pâtachiot"
POKEMON.model = "models/aeris/pokemon/patachiot/patachiot.mdl"
POKEMON.description = "Pas de description disponible."
POKEMON.tall = 0.3
POKEMON.weight = 10.9
POKEMON.hp = 118
POKEMON.type = "fairy"
POKEMON.species = "Chiot"
POKEMON.defenses = {
    ["steel"] = false,
    ["poison"] = false,
    ["dragon"] = true,
    ["fight"] = true,
    ["insect"] = true,
    ["dark"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

