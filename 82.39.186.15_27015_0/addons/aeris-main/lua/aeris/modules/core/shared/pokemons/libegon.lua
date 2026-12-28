-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/libegon.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "libegon"
POKEMON.name = "Libégon"
POKEMON.model = "models/aeris/swsh/libegon.mdl"
POKEMON.description = "Son puissant battement d’ailes provoque des tempêtes de sable. On l’appelle “esprit du désert”."
POKEMON.tall = 2.0
POKEMON.weight = 82.0
POKEMON.hp = 140
POKEMON.type = {"ground", "dragon"}
POKEMON.species = "Pokémon Mystique"
POKEMON.defenses = {
    ["ice"] = false,
    ["dragon"] = false,
    ["fairy"] = false,
    ["electrik"] = true,
    ["poison"] = true,
    ["fire"] = true,
    ["rock"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

