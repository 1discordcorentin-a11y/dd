-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/dracaufeu.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "dracaufeu"
POKEMON.name = "Dracaufeu"
POKEMON.model = "models/aeris/swsh/dracaufeu.mdl"
POKEMON.description = "On raconte que la flamme du Dracaufeu s’intensifie après un combat difficile."
POKEMON.tall = 1.7
POKEMON.weight = 90.5
POKEMON.hp = 139
POKEMON.type = {"fire", "air"}
POKEMON.species = "Pokémon Flamme"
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

