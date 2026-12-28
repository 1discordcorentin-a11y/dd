-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/miascarade.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "miascarade"
POKEMON.name = "Miascarade"
POKEMON.model = "models/aeris/pokemon/miascarade/miascarade.mdl"
POKEMON.description = "Pas de description disponible."
POKEMON.tall = 1.5
POKEMON.weight = 31.2
POKEMON.hp = 138
POKEMON.type = {"plant", "dark"}
POKEMON.species = "Magicien"
POKEMON.defenses = {
    ["poison"] = false,
    ["fairy"] = false,
    ["ice"] = false,
    ["fight"] = false,
    ["psychic"] = true,
    ["dark"] = true,
    ["water"] = true,
    ["ground"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

