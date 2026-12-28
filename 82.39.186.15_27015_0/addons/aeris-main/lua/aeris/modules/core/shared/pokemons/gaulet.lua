-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/gaulet.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "gaulet"
POKEMON.name = "Gaulet"
POKEMON.model = "models/aeris/pokemon/gaulet/gaulet.mdl"
POKEMON.description = "Il danse en faisant tournoyer les coupoles en forme de Poké Ball de ses bras pour attirer ses proies."
POKEMON.tall = 0.6
POKEMON.weight = 10.5
POKEMON.hp = 157
POKEMON.type = {"plant", "poison"}
POKEMON.species = "Pokémon Champignon"
POKEMON.defenses = {
    ["ice"] = false,
    ["fire"] = false,
    ["air"] = false,
    ["psychic"] = false,
    ["fairy"] = true,
    ["fight"] = true,
    ["water"] = true,
    ["electrik"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

