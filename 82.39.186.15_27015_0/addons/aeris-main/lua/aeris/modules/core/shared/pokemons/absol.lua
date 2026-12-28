-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/absol.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "absol"
POKEMON.name = "Absol"
POKEMON.model = "models/aeris/pokemon/absol/absol.mdl"
POKEMON.description = "La capacité de sa corne à sentir les catastrophes ayant trop attiré l’attention sur lui, il vit reclus."
POKEMON.tall = 1.2
POKEMON.weight = 47.0
POKEMON.hp = 132
POKEMON.type = "dark"
POKEMON.species = "Pokémon Désastre"
POKEMON.defenses = {
    ["fairy"] = false,
    ["fight"] = false,
    ["insect"] = false,
    ["psychic"] = true,
    ["ghost"] = true,
    ["dark"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

