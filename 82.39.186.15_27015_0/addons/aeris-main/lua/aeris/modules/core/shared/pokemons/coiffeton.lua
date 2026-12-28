-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/coiffeton.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "coiffeton"
POKEMON.name = "Coiffeton"
POKEMON.model = "models/aeris/pokemon/coiffeton/coiffeton.mdl"
POKEMON.description = "Pas de description disponible."
POKEMON.tall = 0.5
POKEMON.weight = 6.1
POKEMON.hp = 128
POKEMON.type = "water"
POKEMON.species = "Caneton"
POKEMON.defenses = {
    ["plant"] = false,
    ["electrik"] = false,
    ["steel"] = true,
    ["water"] = true,
    ["ice"] = true,
    ["fire"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

