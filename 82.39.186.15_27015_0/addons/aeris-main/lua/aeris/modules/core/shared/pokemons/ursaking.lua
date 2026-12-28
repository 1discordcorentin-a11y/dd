-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/ursaking.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "ursaking"
POKEMON.name = "Ursaking"
POKEMON.model = "models/aeris/pokemon/ursaking/ursaking.mdl"
POKEMON.description = "Pas de description disponible."
POKEMON.tall = 2.4
POKEMON.weight = 290.0
POKEMON.hp = 165
POKEMON.type = {"ground", "neutral"}
POKEMON.species = "Pokémon Tourbe"
POKEMON.defenses = {
    ["plant"] = false,
    ["water"] = false,
    ["ice"] = false,
    ["fight"] = false,
    ["electrik"] = true,
    ["ghost"] = true,
    ["poison"] = true,
    ["rock"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

