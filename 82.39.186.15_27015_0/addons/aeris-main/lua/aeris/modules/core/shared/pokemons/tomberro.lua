-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/tomberro.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "tomberro"
POKEMON.name = "Tomberro"
POKEMON.model = "models/aeris/pokemon/tomberro/tomberro.mdl"
POKEMON.description = "Pas de description disponible."
POKEMON.tall = 2.0
POKEMON.weight = 15.0
POKEMON.hp = 136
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

