-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/glaivodo.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "glaivodo"
POKEMON.name = "Glaivodo"
POKEMON.model = "models/aeris/pokemon/glaivodo/glaivodo.mdl"
POKEMON.description = "Pas de description disponible."
POKEMON.tall = 2.1
POKEMON.weight = 210.0
POKEMON.hp = 158
POKEMON.type = {"dragon", "ice"}
POKEMON.species = "Dragon Glace"
POKEMON.defenses = {
    ["fairy"] = false,
    ["fight"] = false,
    ["dragon"] = false,
    ["steel"] = false,
    ["plant"] = true,
    ["water"] = true,
    ["electrik"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

