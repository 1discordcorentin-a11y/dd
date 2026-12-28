-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/ningale.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "ningale"
POKEMON.name = "Ningale"
POKEMON.model = "models/aeris/swsh/ningale.mdl"
POKEMON.description = "Il grandit sous terre et se repère grâce à ses antennes car ses yeux sont quasiment aveugles."
POKEMON.tall = 0.5
POKEMON.weight = 5.5
POKEMON.hp = 116
POKEMON.type = {"insect", "ground"}
POKEMON.species = "Pokémon Apprenti"
POKEMON.defenses = {
    ["ice"] = false,
    ["water"] = false,
    ["fire"] = false,
    ["air"] = false,
    ["electrik"] = true,
    ["fight"] = true,
    ["poison"] = true,
    ["ground"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

