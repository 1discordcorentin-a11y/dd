-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/meltan.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "meltan"
POKEMON.name = "Meltan"
POKEMON.model = "models/aeris/swsh/meltan.mdl"
POKEMON.description = "Ce Pokémon fait fondre le fer et les autres métaux contenus dans le sol pour les intégrer à son corps composé d’acier fondu."
POKEMON.tall = 0.2
POKEMON.weight = 8.0
POKEMON.hp = 123
POKEMON.type = "steel"
POKEMON.species = "Pokémon Écrou"
POKEMON.defenses = {
    ["fire"] = false,
    ["fight"] = false,
    ["ground"] = false,
    ["poison"] = true,
    ["air"] = true,
    ["ice"] = true,
    ["neutral"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

