-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/yuyu.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "yuyu"
POKEMON.name = "Yuyu"
POKEMON.model = "models/aeris/pokemon/yuyu/yuyu.mdl"
POKEMON.description = "Pas de description disponible."
POKEMON.tall = 0.4
POKEMON.weight = 4.9
POKEMON.hp = 128
POKEMON.type = {"dark", "fire"}
POKEMON.species = "Fléau"
POKEMON.defenses = {
    ["fight"] = false,
    ["water"] = false,
    ["ground"] = false,
    ["rock"] = false,
    ["psychic"] = true,
    ["ghost"] = true,
    ["dark"] = true,
    ["ice"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

