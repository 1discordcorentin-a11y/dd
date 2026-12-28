-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/pyronille.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "pyronille"
POKEMON.name = "Pyronille"
POKEMON.model = "models/aeris/pokemon/pyronille/pyronille.mdl"
POKEMON.description = "On dit que ce Pokémon serait né du soleil. Lorsqu’il évolue, tout son corps est enveloppé de flammes."
POKEMON.tall = 1.1
POKEMON.weight = 28.8
POKEMON.hp = 128
POKEMON.type = {"insect", "fire"}
POKEMON.species = "Pokémon Torche"
POKEMON.defenses = {
    ["water"] = false,
    ["air"] = false,
    ["rock"] = false,
    ["fairy"] = true,
    ["fight"] = true,
    ["ice"] = true,
    ["insect"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

