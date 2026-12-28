-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/gigalithe.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "gigalithe"
POKEMON.name = "Gigalithe"
POKEMON.model = "models/aeris/swsh/gigalithe.mdl"
POKEMON.description = "Il comprime de l’énergie dans son corps, et ses attaques sont assez puissantes pour renverser des montagnes."
POKEMON.tall = 1.7
POKEMON.weight = 260.0
POKEMON.hp = 142
POKEMON.type = "rock"
POKEMON.species = "Pokémon Surpression"
POKEMON.defenses = {
    ["fight"] = false,
    ["water"] = false,
    ["ground"] = false,
    ["steel"] = false,
    ["neutral"] = true,
    ["poison"] = true,
    ["air"] = true,
    ["fire"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

