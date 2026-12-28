-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/flagadoss.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "flagadoss"
POKEMON.name = "Flagadoss"
POKEMON.model = "models/aeris/pokemon/flagadoss/flagadoss.mdl"
POKEMON.description = "Ce grand benêt connaît des éclairs de lucidité lorsque le Kokiyas de sa queue se met à mordre."
POKEMON.tall = 1.6
POKEMON.weight = 78.5
POKEMON.hp = 148
POKEMON.type = {"water", "psychic"}
POKEMON.species = "Pokémon Symbiose"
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

