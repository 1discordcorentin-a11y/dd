-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/ramoloss.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "ramoloss"
POKEMON.name = "Ramoloss"
POKEMON.model = "models/aeris/pokemon/ramoloss/ramoloss.mdl"
POKEMON.description = "Bien que lent, c’est un pêcheur adroit qui utilise sa queue. Elle est insensible aux morsures."
POKEMON.tall = 1.2
POKEMON.weight = 36.0
POKEMON.hp = 145
POKEMON.type = {"water", "psychic"}
POKEMON.species = "Pokémon Crétin"
POKEMON.defenses = {
    ["dark"] = false,
    ["insect"] = false,
    ["electrik"] = false,
    ["plant"] = false,
    ["psychic"] = true,
    ["ice"] = true,
    ["water"] = true,
    ["fight"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

