-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/frissonille.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "frissonille"
POKEMON.name = "Frissonille"
POKEMON.model = "models/aeris/swsh/frissonille.mdl"
POKEMON.description = "Il crache un fil gelé qu’il utilise pour s’accrocher à une branche : il dort ainsi en imitant une stalactite."
POKEMON.tall = 0.3
POKEMON.weight = 3.8
POKEMON.hp = 115
POKEMON.type = {"ice", "insect"}
POKEMON.species = "Pokémon Ver"
POKEMON.defenses = {
    ["steel"] = false,
    ["air"] = false,
    ["fire"] = false,
    ["rock"] = false,
    ["ice"] = true,
    ["ground"] = true,
    ["plant"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

