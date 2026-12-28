-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/noctunoir.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "noctunoir"
POKEMON.name = "Noctunoir"
POKEMON.model = "models/aeris/swsh/noctunoir.mdl"
POKEMON.description = "Son corps se replie sur lui-même pour emprisonner les esprits perdus et les ramener chez eux."
POKEMON.tall = 2.2
POKEMON.weight = 106.6
POKEMON.hp = 122
POKEMON.type = "ghost"
POKEMON.species = "Pokémon Mainpince"
POKEMON.defenses = {
    ["dark"] = false,
    ["ghost"] = false,
    ["fight"] = true,
    ["neutral"] = true,
    ["poison"] = true,
    ["insect"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

