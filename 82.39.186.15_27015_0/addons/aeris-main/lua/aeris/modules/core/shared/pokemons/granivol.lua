-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/granivol.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "granivol"
POKEMON.name = "Granivol"
POKEMON.model = "models/aeris/pokemon/granivol/granivol.mdl"
POKEMON.description = "Il dérive avec le vent. Sa présence en nombre dans les champs et les montagnes annonce le printemps."
POKEMON.tall = 0.4
POKEMON.weight = 0.5
POKEMON.hp = 118
POKEMON.type = {"plant", "air"}
POKEMON.species = "Pokémon Pissenlit"
POKEMON.defenses = {
    ["poison"] = false,
    ["ice"] = false,
    ["fire"] = false,
    ["air"] = false,
    ["ground"] = true,
    ["plant"] = true,
    ["water"] = true,
    ["fight"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

