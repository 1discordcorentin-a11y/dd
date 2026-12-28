-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/fragroin.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "fragroin"
POKEMON.name = "Fragroin"
POKEMON.model = "models/aeris/pokemon/fragroin/fragroin.mdl"
POKEMON.description = "Pas de description disponible."
POKEMON.tall = 1.0
POKEMON.weight = 120.0
POKEMON.hp = 155
POKEMON.type = "neutral"
POKEMON.species = "Pourceau"
POKEMON.defenses = {
    ["fight"] = false,
    ["ghost"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

