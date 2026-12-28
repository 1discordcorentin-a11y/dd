-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/mimitoss.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "mimitoss"
POKEMON.name = "Mimitoss"
POKEMON.model = "models/aeris/pokemon/mimitoss/mimitoss.mdl"
POKEMON.description = "Ses grands yeux sont en fait des amas d’yeux minuscules. La nuit, il est attiré par la lumière."
POKEMON.tall = 1.0
POKEMON.weight = 30.0
POKEMON.hp = 130
POKEMON.type = {"insect", "poison"}
POKEMON.species = "Pokémon Vermine"
POKEMON.defenses = {
    ["fire"] = false,
    ["air"] = false,
    ["psychic"] = false,
    ["rock"] = false,
    ["poison"] = true,
    ["fairy"] = true,
    ["fight"] = true,
    ["insect"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

