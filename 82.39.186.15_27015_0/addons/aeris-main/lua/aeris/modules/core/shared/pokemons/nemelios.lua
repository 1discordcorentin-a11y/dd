-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/nemelios.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "nemelios"
POKEMON.name = "Némélios"
POKEMON.model = "models/aeris/pokemon/nemelios/nemelios.mdl"
POKEMON.description = "Le mâle qui possède la crinière de feu la plus imposante devient le chef de la horde."
POKEMON.tall = 1.5
POKEMON.weight = 81.5
POKEMON.hp = 143
POKEMON.type = {"fire", "neutral"}
POKEMON.species = "Pokémon Royal"
POKEMON.defenses = {
    ["fight"] = false,
    ["water"] = false,
    ["ground"] = false,
    ["rock"] = false,
    ["ghost"] = true,
    ["fairy"] = true,
    ["ice"] = true,
    ["insect"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

