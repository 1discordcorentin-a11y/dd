-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/tic.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "tic"
POKEMON.name = "Tic"
POKEMON.model = "models/aeris/swsh/tic.mdl"
POKEMON.description = "La compatibilité entre ses deux rouages est prédéterminée. Ceux-ci ne se fixeront à aucun autre."
POKEMON.tall = 0.3
POKEMON.weight = 21.0
POKEMON.hp = 120
POKEMON.type = "steel"
POKEMON.species = "Pokémon Engrenage"
POKEMON.defenses = {
    ["fight"] = false,
    ["fire"] = false,
    ["ground"] = false,
    ["poison"] = true,
    ["neutral"] = true,
    ["psychic"] = true,
    ["fairy"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

