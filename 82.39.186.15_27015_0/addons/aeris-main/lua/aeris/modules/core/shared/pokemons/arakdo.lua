-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/arakdo.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "arakdo"
POKEMON.name = "Arakdo"
POKEMON.model = "models/aeris/pokemon/arakdo/arakdo.mdl"
POKEMON.description = "Il semble patiner sur l’eau. Le parfum diffusé par le sommet de sa tête sert à attirer ses proies."
POKEMON.tall = 0.5
POKEMON.weight = 1.7
POKEMON.hp = 120
POKEMON.type = {"insect", "water"}
POKEMON.species = "Pokémon Maresurfeur"
POKEMON.defenses = {
    ["electrik"] = false,
    ["air"] = false,
    ["rock"] = false,
    ["fight"] = true,
    ["ice"] = true,
    ["water"] = true,
    ["ground"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

