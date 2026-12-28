-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/nigirigon.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "nigirigon"
POKEMON.name = "Nigirigon"
POKEMON.model = "models/aeris/pokemon/nigirigon/nigirigon.mdl"
POKEMON.description = "Pas de description disponible."
POKEMON.tall = 0.3
POKEMON.weight = 8.0
POKEMON.hp = 134
POKEMON.type = {"dragon", "water"}
POKEMON.species = "Mimétisme"
POKEMON.defenses = {
    ["dragon"] = false,
    ["fairy"] = false,
    ["steel"] = true,
    ["water"] = true,
    ["fire"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

