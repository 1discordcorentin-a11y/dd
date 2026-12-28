-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/manzai.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "manzai"
POKEMON.name = "Manzaï"
POKEMON.model = "models/aeris/swsh/manzai.mdl"
POKEMON.description = "Adepte des climats secs, il régule son humidité en laissant couler ce qui ressemble à des larmes."
POKEMON.tall = 0.5
POKEMON.weight = 15.0
POKEMON.hp = 125
POKEMON.type = "rock"
POKEMON.species = "Pokémon Bonsaï"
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

