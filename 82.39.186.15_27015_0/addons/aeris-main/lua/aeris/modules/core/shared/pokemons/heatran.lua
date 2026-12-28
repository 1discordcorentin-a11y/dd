-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/heatran.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "heatran"
POKEMON.name = "Heatran"
POKEMON.model = "models/aeris/pokemon/heatran/heatran.mdl"
POKEMON.description = "Son corps est composé d’acier brut dont certaines parties ont fondu à cause de sa propre chaleur."
POKEMON.tall = 1.7
POKEMON.weight = 430.0
POKEMON.hp = 146
POKEMON.type = {"fire", "steel"}
POKEMON.species = "Pokémon Caldeira"
POKEMON.defenses = {
    ["water"] = false,
    ["fight"] = false,
    ["ground"] = false,
    ["poison"] = true,
    ["ice"] = true,
    ["air"] = true,
    ["steel"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

