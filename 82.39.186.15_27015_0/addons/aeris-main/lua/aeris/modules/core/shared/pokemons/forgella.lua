-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/forgella.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "forgella"
POKEMON.name = "Forgella"
POKEMON.model = "models/aeris/pokemon/forgella/forgella.mdl"
POKEMON.description = "Pas de description disponible."
POKEMON.tall = 0.7
POKEMON.weight = 59.1
POKEMON.hp = 132
POKEMON.type = {"fairy", "steel"}
POKEMON.species = "Marteau"
POKEMON.defenses = {
    ["fire"] = false,
    ["ground"] = false,
    ["dragon"] = true,
    ["poison"] = true,
    ["neutral"] = true,
    ["psychic"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

