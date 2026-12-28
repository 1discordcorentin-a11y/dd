-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/coconfort.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "coconfort"
POKEMON.name = "Coconfort"
POKEMON.model = "models/aeris/pokemon/coconfort/coconfort.mdl"
POKEMON.description = "Il se cache sous les feuilles et les branches pour fuir les prédateurs en attendant d’évoluer."
POKEMON.tall = 0.6
POKEMON.weight = 10.0
POKEMON.hp = 122
POKEMON.type = {"insect", "poison"}
POKEMON.species = "Pokémon Cocon"
POKEMON.defenses = {
    ["fire"] = false,
    ["air"] = false,
    ["psychic"] = false,
    ["rock"] = false,
    ["poison"] = true,
    ["fairy"] = true,
    ["fight"] = true,
    ["insect"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

