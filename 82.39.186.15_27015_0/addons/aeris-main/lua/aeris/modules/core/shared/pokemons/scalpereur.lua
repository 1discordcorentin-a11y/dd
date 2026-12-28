-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/scalpereur.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "scalpereur"
POKEMON.name = "Scalpereur"
POKEMON.model = "models/aeris/pokemon/scalpereur/scalpereur.mdl"
POKEMON.description = "Pas de description disponible."
POKEMON.tall = 2.0
POKEMON.weight = 120.0
POKEMON.hp = 150
POKEMON.type = {"dark", "steel"}
POKEMON.species = "Pourfendant"
POKEMON.defenses = {
    ["fight"] = false,
    ["fire"] = false,
    ["ground"] = false,
    ["poison"] = true,
    ["psychic"] = true,
    ["neutral"] = true,
    ["dark"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

