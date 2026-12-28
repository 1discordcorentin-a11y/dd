-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/roserade.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "roserade"
POKEMON.name = "Roserade"
POKEMON.model = "models/aeris/swsh/roserade.mdl"
POKEMON.description = "Ses mains contenant chacune des toxines différentes sont capables d’asséner de puissants coups."
POKEMON.tall = 0.9
POKEMON.weight = 14.5
POKEMON.hp = 130
POKEMON.type = {"plant", "poison"}
POKEMON.species = "Pokémon Bouquet"
POKEMON.defenses = {
    ["air"] = false,
    ["fire"] = false,
    ["psychic"] = false,
    ["ice"] = false,
    ["fight"] = true,
    ["electrik"] = true,
    ["fairy"] = true,
    ["water"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

