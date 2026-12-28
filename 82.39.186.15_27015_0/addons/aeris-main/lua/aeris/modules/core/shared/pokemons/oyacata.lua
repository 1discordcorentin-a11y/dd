-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/oyacata.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "oyacata"
POKEMON.name = "Oyacata"
POKEMON.model = "models/aeris/pokemon/oyacata/oyacata.mdl"
POKEMON.description = "Pas de description disponible."
POKEMON.tall = 12.0
POKEMON.weight = 220.0
POKEMON.hp = 175
POKEMON.type = "water"
POKEMON.species = "Grand Silure"
POKEMON.defenses = {
    ["plant"] = false,
    ["electrik"] = false,
    ["steel"] = true,
    ["water"] = true,
    ["ice"] = true,
    ["fire"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

