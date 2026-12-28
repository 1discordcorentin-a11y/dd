-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/carmache.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "carmache"
POKEMON.name = "Carmache"
POKEMON.model = "models/aeris/pokemon/carmache/carmache.mdl"
POKEMON.description = "Toujours à la recherche d’objets brillants, il arpente les grottes pour constituer son butin."
POKEMON.tall = 1.4
POKEMON.weight = 56.0
POKEMON.hp = 134
POKEMON.type = {"dragon", "ground"}
POKEMON.species = "Pokémon Caverne"
POKEMON.defenses = {
    ["ice"] = false,
    ["dragon"] = false,
    ["fairy"] = false,
    ["electrik"] = true,
    ["poison"] = true,
    ["fire"] = true,
    ["rock"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

