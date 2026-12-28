-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/bruyverne.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "bruyverne"
POKEMON.name = "Bruyverne"
POKEMON.model = "models/aeris/swsh/bruyverne.mdl"
POKEMON.description = "Les nuits sans lune, il quadrille le ciel à la recherche d’une proie. Dans l’obscurité, aucun Pokémon ne peut rivaliser avec lui."
POKEMON.tall = 1.5
POKEMON.weight = 85.0
POKEMON.hp = 142
POKEMON.type = {"air", "dragon"}
POKEMON.species = "Pokémon Ondes"
POKEMON.defenses = {
    ["ice"] = false,
    ["dragon"] = false,
    ["fairy"] = false,
    ["rock"] = false,
    ["ground"] = true,
    ["fight"] = true,
    ["water"] = true,
    ["insect"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

