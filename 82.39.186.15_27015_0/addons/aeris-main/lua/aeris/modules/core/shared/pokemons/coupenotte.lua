-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/coupenotte.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "coupenotte"
POKEMON.name = "Coupenotte"
POKEMON.model = "models/aeris/swsh/coupenotte.mdl"
POKEMON.description = "Il broie les Baies à grands coups de crocs. Ceux-ci repoussent plusieurs fois, toujours plus forts et aiguisés."
POKEMON.tall = 0.6
POKEMON.weight = 18.0
POKEMON.hp = 123
POKEMON.type = "dragon"
POKEMON.species = "Pokémon Crocs"
POKEMON.defenses = {
    ["ice"] = false,
    ["dragon"] = false,
    ["fairy"] = false,
    ["plant"] = true,
    ["water"] = true,
    ["fire"] = true,
    ["electrik"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

