-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/girafarig.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "girafarig"
POKEMON.name = "Girafarig"
POKEMON.model = "models/aeris/pokemon/girafarig/girafarig.mdl"
POKEMON.description = "La tête qu’il a sur la queue dispose de son propre cerveau et lui permet de couvrir ses arrières."
POKEMON.tall = 1.5
POKEMON.weight = 41.5
POKEMON.hp = 135
POKEMON.type = {"neutral", "psychic"}
POKEMON.species = "Pokémon Long-Cou"
POKEMON.defenses = {
    ["dark"] = false,
    ["insect"] = false,
    ["ghost"] = true,
    ["psychic"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

