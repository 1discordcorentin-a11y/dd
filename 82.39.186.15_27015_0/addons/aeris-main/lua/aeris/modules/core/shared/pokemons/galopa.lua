-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/galopa.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "galopa"
POKEMON.name = "Galopa"
POKEMON.model = "models/aeris/swsh/galopa.mdl"
POKEMON.description = "Au grand galop, sa crinière de feu disperse au vent une myriade d’étincelles ardentes."
POKEMON.tall = 1.7
POKEMON.weight = 95.0
POKEMON.hp = 132
POKEMON.type = "fire"
POKEMON.species = "Pokémon Cheval Feu"
POKEMON.defenses = {
    ["water"] = false,
    ["ground"] = false,
    ["rock"] = false,
    ["fairy"] = true,
    ["ice"] = true,
    ["insect"] = true,
    ["fire"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

