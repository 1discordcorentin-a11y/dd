-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/tyranocif.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "tyranocif"
POKEMON.name = "Tyranocif"
POKEMON.model = "models/aeris/swsh/tyranocif.mdl"
POKEMON.description = "Lorsqu’il est en colère, il abat des montagnes et enterre des fleuves. On doit alors modifier les cartes."
POKEMON.tall = 2.0
POKEMON.weight = 202.0
POKEMON.hp = 150
POKEMON.type = {"rock", "dark"}
POKEMON.species = "Pokémon Armure"
POKEMON.defenses = {
    ["fairy"] = false,
    ["fight"] = false,
    ["water"] = false,
    ["insect"] = false,
    ["psychic"] = true,
    ["neutral"] = true,
    ["poison"] = true,
    ["dark"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

