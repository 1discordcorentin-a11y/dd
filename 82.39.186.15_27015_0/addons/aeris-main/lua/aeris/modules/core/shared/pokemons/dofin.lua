-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/dofin.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "dofin"
POKEMON.name = "Dofin"
POKEMON.model = "models/aeris/pokemon/dofin/dofin.mdl"
POKEMON.description = "Pas de description disponible."
POKEMON.tall = 1.3
POKEMON.weight = 60.2
POKEMON.hp = 135
POKEMON.type = "water"
POKEMON.species = "Dauphin"
POKEMON.defenses = {
    ["plant"] = false,
    ["electrik"] = false,
    ["steel"] = true,
    ["water"] = true,
    ["ice"] = true,
    ["fire"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

