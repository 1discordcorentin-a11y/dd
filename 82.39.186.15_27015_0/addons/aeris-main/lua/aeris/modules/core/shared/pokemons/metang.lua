-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/metang.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "metang"
POKEMON.name = "Métang"
POKEMON.model = "models/aeris/pokemon/metang/metang.mdl"
POKEMON.description = "Il est formé de deux Terhal soudés. Son corps de fer résiste à un choc avec un avion à réaction."
POKEMON.tall = 1.2
POKEMON.weight = 202.5
POKEMON.hp = 130
POKEMON.type = {"steel", "psychic"}
POKEMON.species = "Pokémon Pincefer"
POKEMON.defenses = {
    ["ghost"] = false,
    ["fire"] = false,
    ["dark"] = false,
    ["ground"] = false,
    ["poison"] = true,
    ["air"] = true,
    ["ice"] = true,
    ["steel"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

