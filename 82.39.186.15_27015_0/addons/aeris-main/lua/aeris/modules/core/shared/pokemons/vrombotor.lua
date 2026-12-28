-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/vrombotor.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "vrombotor"
POKEMON.name = "Vrombotor"
POKEMON.model = "models/aeris/pokemon/vrombotor/vrombotor.mdl"
POKEMON.description = "Pas de description disponible."
POKEMON.tall = 1.8
POKEMON.weight = 120.0
POKEMON.hp = 140
POKEMON.type = {"steel", "poison"}
POKEMON.species = "Polycylindre"
POKEMON.defenses = {
    ["fire"] = false,
    ["ground"] = false,
    ["poison"] = true,
    ["neutral"] = true,
    ["fairy"] = true,
    ["ice"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

