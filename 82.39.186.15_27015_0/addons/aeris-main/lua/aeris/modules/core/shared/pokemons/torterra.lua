-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/torterra.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "torterra"
POKEMON.name = "Torterra"
POKEMON.model = "models/aeris/pokemon/torterra/torterra.mdl"
POKEMON.description = "Certains petits Pokémon peuvent naître sur son dos et y passer toute leur vie."
POKEMON.tall = 2.2
POKEMON.weight = 310.0
POKEMON.hp = 148
POKEMON.type = {"plant", "ground"}
POKEMON.species = "Pokémon Continent"
POKEMON.defenses = {
    ["air"] = false,
    ["fire"] = false,
    ["ice"] = false,
    ["insect"] = false,
    ["electrik"] = true,
    ["rock"] = true,
    ["ground"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

