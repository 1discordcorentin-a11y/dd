-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/otarlette.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "otarlette"
POKEMON.name = "Otarlette"
POKEMON.model = "models/aeris/swsh/otarlette.mdl"
POKEMON.description = "Danseur hors pair, il produit des ballons d’eau à la chaîne afin d’éclabousser l’adversaire lors d’un impitoyable ballet funeste."
POKEMON.tall = 0.6
POKEMON.weight = 17.5
POKEMON.hp = 130
POKEMON.type = "water"
POKEMON.species = "Pokémon Starlette"
POKEMON.defenses = {
    ["plant"] = false,
    ["electrik"] = false,
    ["steel"] = true,
    ["water"] = true,
    ["ice"] = true,
    ["fire"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

