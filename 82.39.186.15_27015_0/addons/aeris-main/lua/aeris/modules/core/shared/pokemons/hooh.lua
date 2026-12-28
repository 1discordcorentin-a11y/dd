-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/hooh.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "hooh"
POKEMON.name = "Ho-Oh"
POKEMON.model = "models/aeris/pokemon/hooh/hooh.mdl"
POKEMON.description = "Ses plumes possèdent sept couleurs. On prétend que sa vue apporte la joie éternelle."
POKEMON.tall = 3.8
POKEMON.weight = 199.0
POKEMON.hp = 153
POKEMON.type = {"fire", "air"}
POKEMON.species = "Pokémon Arcenciel"
POKEMON.defenses = {
    ["rock"] = false,
    ["water"] = false,
    ["electrik"] = false,
    ["ground"] = true,
    ["steel"] = true,
    ["fight"] = true,
    ["insect"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

