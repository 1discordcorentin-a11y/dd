-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/nigosier.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "nigosier"
POKEMON.name = "Nigosier"
POKEMON.model = "models/aeris/swsh/nigosier.mdl"
POKEMON.description = "Il est assez puissant pour terrasser un ennemi d’un seul coup, mais il est tellement nigaud qu’il oublie contre qui il se bat."
POKEMON.tall = 0.8
POKEMON.weight = 18.0
POKEMON.hp = 135
POKEMON.type = {"air", "water"}
POKEMON.species = "Pokémon Avaltouron"
POKEMON.defenses = {
    ["electrik"] = false,
    ["rock"] = false,
    ["ground"] = true,
    ["fight"] = true,
    ["water"] = true,
    ["insect"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

