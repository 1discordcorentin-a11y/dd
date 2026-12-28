-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/vrombi.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "vrombi"
POKEMON.name = "Vrombi"
POKEMON.model = "models/aeris/pokemon/vrombi/vrombi.mdl"
POKEMON.description = "Pas de description disponible."
POKEMON.tall = 1.0
POKEMON.weight = 35.0
POKEMON.hp = 122
POKEMON.type = {"steel", "poison"}
POKEMON.species = "Monocylindre"
POKEMON.defenses = {
    ["fire"] = false,
    ["ground"] = false,
    ["poison"] = true,
    ["neutral"] = true,
    ["fairy"] = true,
    ["ice"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

