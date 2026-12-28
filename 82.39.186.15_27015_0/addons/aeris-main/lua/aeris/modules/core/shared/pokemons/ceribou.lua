-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/ceribou.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "ceribou"
POKEMON.name = "Ceribou"
POKEMON.model = "models/aeris/swsh/ceribou.mdl"
POKEMON.description = "Sa petite boule rose est nutritive et délicieuse. Les Étourmi en raffolent."
POKEMON.tall = 0.4
POKEMON.weight = 3.3
POKEMON.hp = 122
POKEMON.type = "plant"
POKEMON.species = "Pokémon Cerise"
POKEMON.defenses = {
    ["poison"] = false,
    ["ice"] = false,
    ["insect"] = false,
    ["air"] = false,
    ["plant"] = true,
    ["water"] = true,
    ["ground"] = true,
    ["electrik"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

