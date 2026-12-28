-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/baojian.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "baojian"
POKEMON.name = "Baojian"
POKEMON.model = "models/aeris/pokemon/baojian/baojian.mdl"
POKEMON.description = "Pas de description disponible."
POKEMON.tall = 1.9
POKEMON.weight = 152.2
POKEMON.hp = 140
POKEMON.type = {"dark", "ice"}
POKEMON.species = "Fléau"
POKEMON.defenses = {
    ["fairy"] = false,
    ["fight"] = false,
    ["insect"] = false,
    ["fire"] = false,
    ["psychic"] = true,
    ["ice"] = true,
    ["dark"] = true,
    ["ghost"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

