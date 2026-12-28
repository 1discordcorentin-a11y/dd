-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/quartermac.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "quartermac"
POKEMON.name = "Quartermac"
POKEMON.model = "models/aeris/swsh/quartermac.mdl"
POKEMON.description = "Ils se rassemblent par groupes de vingt. Dans cette formation très soudée, nul ne songerait une seule seconde à abandonner ses alliés."
POKEMON.tall = 2.0
POKEMON.weight = 82.8
POKEMON.hp = 150
POKEMON.type = "fight"
POKEMON.species = "Pokémon Coopération"
POKEMON.defenses = {
    ["psychic"] = false,
    ["air"] = false,
    ["fairy"] = false,
    ["insect"] = true,
    ["dark"] = true,
    ["rock"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

