-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/teraclope.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "teraclope"
POKEMON.name = "Téraclope"
POKEMON.model = "models/aeris/swsh/teraclope.mdl"
POKEMON.description = "Il cherche des feux follets pour les avaler. Ce qui se passe alors dans son corps est un mystère."
POKEMON.tall = 1.6
POKEMON.weight = 30.6
POKEMON.hp = 120
POKEMON.type = "ghost"
POKEMON.species = "Pokémon Appel"
POKEMON.defenses = {
    ["dark"] = false,
    ["ghost"] = false,
    ["fight"] = true,
    ["neutral"] = true,
    ["poison"] = true,
    ["insect"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

