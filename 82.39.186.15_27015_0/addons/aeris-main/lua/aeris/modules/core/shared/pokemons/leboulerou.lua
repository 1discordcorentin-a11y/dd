-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/leboulerou.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "leboulerou"
POKEMON.name = "Léboulérou"
POKEMON.model = "models/aeris/pokemon/leboulerou/leboulerou.mdl"
POKEMON.description = "Pas de description disponible."
POKEMON.tall = 0.2
POKEMON.weight = 1.0
POKEMON.hp = 120
POKEMON.type = "insect"
POKEMON.species = "Rouleur"
POKEMON.defenses = {
    ["fire"] = false,
    ["air"] = false,
    ["rock"] = false,
    ["fight"] = true,
    ["ground"] = true,
    ["plant"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

