-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/dispareptil.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "dispareptil"
POKEMON.name = "Dispareptil"
POKEMON.model = "models/aeris/swsh/dispareptil.mdl"
POKEMON.description = "Il vole à une vitesse de 200 km/h et se bat aux côtés d’un Fantyrm, dont il prend soin jusqu’à son évolution."
POKEMON.tall = 1.4
POKEMON.weight = 11.0
POKEMON.hp = 134
POKEMON.type = {"dragon", "ghost"}
POKEMON.species = "Pokémon Baby-sitter"
POKEMON.defenses = {
    ["dark"] = false,
    ["fairy"] = false,
    ["ice"] = false,
    ["dragon"] = false,
    ["fight"] = true,
    ["neutral"] = true,
    ["poison"] = true,
    ["water"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

