-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/delestin.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "delestin"
POKEMON.name = "Délestin"
POKEMON.model = "models/aeris/pokemon/delestin/delestin.mdl"
POKEMON.description = "Pas de description disponible."
POKEMON.tall = 2.5
POKEMON.weight = 90.0
POKEMON.hp = 145
POKEMON.type = {"water", "psychic"}
POKEMON.species = "Décharné"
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

