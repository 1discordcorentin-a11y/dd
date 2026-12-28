-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/kyogre.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "kyogre"
POKEMON.name = "Kyogre"
POKEMON.model = "models/aeris/pokemon/kyogre/kyogre.mdl"
POKEMON.description = "On dit qu’il a fait monter les eaux en causant des pluies diluviennes. Il somnolait dans une fosse marine."
POKEMON.tall = 4.5
POKEMON.weight = 352.0
POKEMON.hp = 150
POKEMON.type = "water"
POKEMON.species = "Pokémon Bassinmarin"
POKEMON.defenses = {
    ["electrik"] = false,
    ["plant"] = false,
    ["ice"] = true,
    ["fire"] = true,
    ["water"] = true,
    ["steel"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

