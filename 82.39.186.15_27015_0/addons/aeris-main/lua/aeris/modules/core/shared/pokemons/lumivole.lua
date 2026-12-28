-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/lumivole.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "lumivole"
POKEMON.name = "Lumivole"
POKEMON.model = "models/aeris/pokemon/lumivole/lumivole.mdl"
POKEMON.description = "Il utilise son doux parfum pour aider Muciole à décrire des arabesques dans le ciel nocturne."
POKEMON.tall = 0.6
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

