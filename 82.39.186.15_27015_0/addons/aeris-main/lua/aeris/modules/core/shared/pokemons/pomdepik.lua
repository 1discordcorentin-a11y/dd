-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/pomdepik.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "pomdepik"
POKEMON.name = "Pomdepik"
POKEMON.model = "models/aeris/pokemon/pomdepik/pomdepik.mdl"
POKEMON.description = "Il ressemble à une pomme de pin. Sa carapace le protège des Pokémon Oiseaux qui le picorent par erreur."
POKEMON.tall = 0.6
POKEMON.weight = 7.2
POKEMON.hp = 125
POKEMON.type = "insect"
POKEMON.species = "Pokémon Ver Caché"
POKEMON.defenses = {
    ["fire"] = false,
    ["air"] = false,
    ["rock"] = false,
    ["fight"] = true,
    ["ground"] = true,
    ["plant"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

