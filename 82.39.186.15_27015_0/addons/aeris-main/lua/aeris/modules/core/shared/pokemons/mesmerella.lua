-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/mesmerella.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "mesmerella"
POKEMON.name = "Mesmérella"
POKEMON.model = "models/aeris/swsh/mesmerella.mdl"
POKEMON.description = "Hypnotise les Pokémon et les gens. Il y a de nombreuses légendes de gens enlevés dans leur sommeil par des Mesmérella."
POKEMON.tall = 0.7
POKEMON.weight = 18.0
POKEMON.hp = 130
POKEMON.type = "psychic"
POKEMON.species = "Pokémon Magouilleur"
POKEMON.defenses = {
    ["insect"] = false,
    ["dark"] = false,
    ["ghost"] = false,
    ["fight"] = true,
    ["psychic"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

