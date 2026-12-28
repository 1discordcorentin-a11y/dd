-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/arboliva.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "arboliva"
POKEMON.name = "Arboliva"
POKEMON.model = "models/aeris/pokemon/arboliva/arboliva.mdl"
POKEMON.description = "Pas de description disponible."
POKEMON.tall = 1.4
POKEMON.weight = 48.2
POKEMON.hp = 139
POKEMON.type = {"plant", "neutral"}
POKEMON.species = "Olive"
POKEMON.defenses = {
    ["air"] = false,
    ["ice"] = false,
    ["poison"] = false,
    ["fight"] = false,
    ["ghost"] = true,
    ["plant"] = true,
    ["electrik"] = true,
    ["water"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

