-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/superdofin.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "superdofin"
POKEMON.name = "Superdofin"
POKEMON.model = "models/aeris/pokemon/superdofin/superdofin.mdl"
POKEMON.description = "Pas de description disponible."
POKEMON.tall = 1.3
POKEMON.weight = 60.2
POKEMON.hp = 150
POKEMON.type = "water"
POKEMON.species = "Dauphin/Super Héros"
POKEMON.defenses = {
    ["plant"] = false,
    ["electrik"] = false,
    ["water"] = true,
    ["steel"] = true,
    ["ice"] = true,
    ["fire"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

