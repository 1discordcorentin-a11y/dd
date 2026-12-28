-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/sorbouboul.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "sorbouboul"
POKEMON.name = "Sorbouboul"
POKEMON.model = "models/aeris/swsh/sorbouboul.mdl"
POKEMON.description = "Il avale de l’eau en grande quantité et la transforme en nuages neigeux. Il souffle du blizzard sur ses ennemis."
POKEMON.tall = 1.3
POKEMON.weight = 57.5
POKEMON.hp = 136
POKEMON.type = "ice"
POKEMON.species = "Pokémon Congère"
POKEMON.defenses = {
    ["fight"] = false,
    ["steel"] = false,
    ["fire"] = false,
    ["rock"] = false,
    ["ice"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

