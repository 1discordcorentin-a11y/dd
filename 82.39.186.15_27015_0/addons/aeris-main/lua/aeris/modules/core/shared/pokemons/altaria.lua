-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/altaria.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "altaria"
POKEMON.name = "Altaria"
POKEMON.model = "models/aeris/pokemon/altaria/altaria.mdl"
POKEMON.description = "Il vole librement en se cachant dans les nuages. Son chant est digne de celui de la plus douée des sopranos."
POKEMON.tall = 1.1
POKEMON.weight = 20.6
POKEMON.hp = 138
POKEMON.type = {"dragon", "air"}
POKEMON.species = "Pokémon Virevolteur"
POKEMON.defenses = {
    ["ice"] = false,
    ["dragon"] = false,
    ["fairy"] = false,
    ["rock"] = false,
    ["ground"] = true,
    ["fight"] = true,
    ["insect"] = true,
    ["fire"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

