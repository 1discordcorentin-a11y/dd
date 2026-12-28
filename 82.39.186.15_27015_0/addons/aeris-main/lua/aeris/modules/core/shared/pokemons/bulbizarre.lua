-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/bulbizarre.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "bulbizarre"
POKEMON.name = "Bulbizarre"
POKEMON.model = "models/aeris/swsh/bulbizarre.mdl"
POKEMON.description = "Au matin de sa vie, la graine sur son dos lui fournit les éléments dont il a besoin pour grandir."
POKEMON.tall = 0.7
POKEMON.weight = 6.9
POKEMON.hp = 122
POKEMON.type = {"plant", "poison"}
POKEMON.species = "Pokémon Graine"
POKEMON.defenses = {
    ["air"] = false,
    ["fire"] = false,
    ["psychic"] = false,
    ["ice"] = false,
    ["fight"] = true,
    ["electrik"] = true,
    ["fairy"] = true,
    ["water"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

