-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/lugulabre.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "lugulabre"
POKEMON.name = "Lugulabre"
POKEMON.model = "models/aeris/swsh/lugulabre.mdl"
POKEMON.description = "Il brûle en aspirant les âmes, et hypnotise ses ennemis en faisant osciller les flammes de ses bras."
POKEMON.tall = 1.0
POKEMON.weight = 34.3
POKEMON.hp = 130
POKEMON.type = {"ghost", "fire"}
POKEMON.species = "Pokémon Invitation"
POKEMON.defenses = {
    ["dark"] = false,
    ["water"] = false,
    ["ground"] = false,
    ["rock"] = false,
    ["fight"] = true,
    ["neutral"] = true,
    ["poison"] = true,
    ["fairy"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

