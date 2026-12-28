-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/terracruel.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "terracruel"
POKEMON.name = "Terracruel"
POKEMON.model = "models/aeris/pokemon/terracruel/terracruel.mdl"
POKEMON.description = "Pas de description disponible."
POKEMON.tall = 1.9
POKEMON.weight = 58.0
POKEMON.hp = 140
POKEMON.type = {"ground", "plant"}
POKEMON.species = "Champiméduse"
POKEMON.defenses = {
    ["ice"] = false,
    ["insect"] = false,
    ["air"] = false,
    ["fire"] = false,
    ["electrik"] = true,
    ["ground"] = true,
    ["rock"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

