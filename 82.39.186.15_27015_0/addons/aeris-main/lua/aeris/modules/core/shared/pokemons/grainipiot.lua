-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/grainipiot.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "grainipiot"
POKEMON.name = "Grainipiot"
POKEMON.model = "models/aeris/swsh/grainipiot.mdl"
POKEMON.description = "Il ressemble à un gland pendu à une branche. Il adore effrayer les autres Pokémon."
POKEMON.tall = 0.5
POKEMON.weight = 4.0
POKEMON.hp = 120
POKEMON.type = "plant"
POKEMON.species = "Pokémon Gland"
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

