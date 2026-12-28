-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/muciole.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "muciole"
POKEMON.name = "Muciole"
POKEMON.model = "models/aeris/pokemon/muciole/muciole.mdl"
POKEMON.description = "Il communique avec ses pairs en allumant son postérieur la nuit. Il adore le doux parfum de Lumivole."
POKEMON.tall = 0.7
POKEMON.weight = 17.7
POKEMON.hp = 132
POKEMON.type = "insect"
POKEMON.species = "Pokémon Luciole"
POKEMON.defenses = {
    ["fire"] = false,
    ["air"] = false,
    ["rock"] = false,
    ["fight"] = true,
    ["ground"] = true,
    ["plant"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

