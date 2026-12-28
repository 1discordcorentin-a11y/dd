-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/nosferalto.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "nosferalto"
POKEMON.name = "Nosferalto"
POKEMON.model = "models/aeris/pokemon/nosferalto/nosferalto.mdl"
POKEMON.description = "Ses crocs acérés et creux peuvent pénétrer la plus épaisse des peaux et sucer le sang de la victime."
POKEMON.tall = 1.6
POKEMON.weight = 55.0
POKEMON.hp = 138
POKEMON.type = {"poison", "air"}
POKEMON.species = "Pokémon Chovsouris"
POKEMON.defenses = {
    ["ice"] = false,
    ["psychic"] = false,
    ["electrik"] = false,
    ["rock"] = false,
    ["ground"] = true,
    ["poison"] = true,
    ["fairy"] = true,
    ["fight"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

