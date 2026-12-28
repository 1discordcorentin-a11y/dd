-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/duralugon.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "duralugon"
POKEMON.name = "Duralugon"
POKEMON.model = "models/aeris/swsh/duralugon.mdl"
POKEMON.description = "Son corps, semblable à du métal poli, allie légèreté et solidité. Malheureusement, il rouille facilement."
POKEMON.tall = 1.8
POKEMON.weight = 40.0
POKEMON.hp = 135
POKEMON.type = {"steel", "dragon"}
POKEMON.species = "Pokémon Alliage"
POKEMON.defenses = {
    ["fight"] = false,
    ["ground"] = false,
    ["poison"] = true,
    ["neutral"] = true,
    ["psychic"] = true,
    ["water"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

