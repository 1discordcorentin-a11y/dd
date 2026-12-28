-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/florizarre.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "florizarre"
POKEMON.name = "Florizarre"
POKEMON.model = "models/aeris/swsh/florizarre.mdl"
POKEMON.description = "Le parfum de sa fleur se fait plus pénétrant les lendemains de pluie. Cela appâte les autres Pokémon."
POKEMON.tall = 2.0
POKEMON.weight = 100.0
POKEMON.hp = 140
POKEMON.type = {"plant", "poison"}
POKEMON.species = "Pokémon Graine"
POKEMON.defenses = {
    ["ice"] = false,
    ["fire"] = false,
    ["air"] = false,
    ["psychic"] = false,
    ["fairy"] = true,
    ["fight"] = true,
    ["water"] = true,
    ["electrik"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

