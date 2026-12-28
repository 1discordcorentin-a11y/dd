-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/maganon.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "maganon"
POKEMON.name = "Maganon"
POKEMON.model = "models/aeris/pokemon/maganon/maganon.mdl"
POKEMON.description = "Quand il lance des boules de feu à plus de 2 000 °C, son corps est comme chauffé à blanc."
POKEMON.tall = 1.6
POKEMON.weight = 68.0
POKEMON.hp = 138
POKEMON.type = "fire"
POKEMON.species = "Pokémon Explosion"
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

