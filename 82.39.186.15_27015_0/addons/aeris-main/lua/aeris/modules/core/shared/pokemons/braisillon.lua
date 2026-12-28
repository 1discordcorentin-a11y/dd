-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/braisillon.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "braisillon"
POKEMON.name = "Braisillon"
POKEMON.model = "models/aeris/pokemon/braisillon/braisillon.mdl"
POKEMON.description = "Il crache des étincelles pour brûler les hautes herbes et attraper les proies surprises qui tentent d’échapper à l’incendie."
POKEMON.tall = 0.7
POKEMON.weight = 16.0
POKEMON.hp = 131
POKEMON.type = {"fire", "air"}
POKEMON.species = "Pokémon Braise"
POKEMON.defenses = {
    ["water"] = false,
    ["electrik"] = false,
    ["rock"] = false,
    ["ground"] = true,
    ["fairy"] = true,
    ["fight"] = true,
    ["insect"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

