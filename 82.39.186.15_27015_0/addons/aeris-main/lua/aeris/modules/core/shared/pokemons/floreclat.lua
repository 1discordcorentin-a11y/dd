-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/floreclat.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "floreclat"
POKEMON.name = "Floréclat"
POKEMON.model = "models/aeris/pokemon/floreclat/floreclat.mdl"
POKEMON.description = "Pas de description disponible."
POKEMON.tall = 1.5
POKEMON.weight = 45.0
POKEMON.hp = 142
POKEMON.type = {"rock", "poison"}
POKEMON.species = "Minerai"
POKEMON.defenses = {
    ["steel"] = false,
    ["water"] = false,
    ["psychic"] = false,
    ["ground"] = false,
    ["neutral"] = true,
    ["poison"] = true,
    ["fairy"] = true,
    ["insect"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

