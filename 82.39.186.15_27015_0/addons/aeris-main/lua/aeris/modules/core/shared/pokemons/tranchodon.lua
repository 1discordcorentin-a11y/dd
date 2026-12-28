-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/tranchodon.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "tranchodon"
POKEMON.name = "Tranchodon"
POKEMON.model = "models/aeris/swsh/tranchodon.mdl"
POKEMON.description = "Il est doux, mais ne pardonne pas à ceux qui viennent saccager son territoire. Ses crocs peuvent découper de l’acier."
POKEMON.tall = 1.8
POKEMON.weight = 105.5
POKEMON.hp = 138
POKEMON.type = "dragon"
POKEMON.species = "Pokémon Hachomenton"
POKEMON.defenses = {
    ["ice"] = false,
    ["dragon"] = false,
    ["fairy"] = false,
    ["plant"] = true,
    ["water"] = true,
    ["fire"] = true,
    ["electrik"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

