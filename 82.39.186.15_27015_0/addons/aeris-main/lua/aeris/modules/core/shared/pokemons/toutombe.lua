-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/toutombe.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "toutombe"
POKEMON.name = "Toutombe"
POKEMON.model = "models/aeris/pokemon/toutombe/toutombe.mdl"
POKEMON.description = "Pas de description disponible."
POKEMON.tall = 0.6
POKEMON.weight = 35.0
POKEMON.hp = 125
POKEMON.type = "ghost"
POKEMON.species = "Fantôchien"
POKEMON.defenses = {
    ["dark"] = false,
    ["ghost"] = false,
    ["fight"] = true,
    ["neutral"] = true,
    ["poison"] = true,
    ["insect"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

