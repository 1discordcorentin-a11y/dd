-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/regice.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "regice"
POKEMON.name = "Regice"
POKEMON.model = "models/aeris/pokemon/regice/regice.mdl"
POKEMON.description = "Son corps est fait de glace datant de l’ère glaciaire. Il contrôle un air gelé de -200 °C."
POKEMON.tall = 1.8
POKEMON.weight = 175.0
POKEMON.hp = 140
POKEMON.type = "ice"
POKEMON.species = "Pokémon Iceberg"
POKEMON.defenses = {
    ["rock"] = false,
    ["fight"] = false,
    ["fire"] = false,
    ["steel"] = false,
    ["ice"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

