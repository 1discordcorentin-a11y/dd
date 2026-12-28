-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/noarfang.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "noarfang"
POKEMON.name = "Noarfang"
POKEMON.model = "models/aeris/swsh/noarfang.mdl"
POKEMON.description = "Ses yeux sont capables de voir distinctement même quand il fait très sombre."
POKEMON.tall = 1.6
POKEMON.weight = 40.8
POKEMON.hp = 150
POKEMON.type = {"neutral", "air"}
POKEMON.species = "Pokémon Hibou"
POKEMON.defenses = {
    ["ice"] = false,
    ["electrik"] = false,
    ["rock"] = false,
    ["ground"] = true,
    ["ghost"] = true,
    ["plant"] = true,
    ["insect"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

