-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/tarenbulle.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "tarenbulle"
POKEMON.name = "Tarenbulle"
POKEMON.model = "models/aeris/swsh/tarenbulle.mdl"
POKEMON.description = "Il se bat en donnant des « coups de bulle ». Les plus petits Pokémon peuvent se retrouver piégés à l’intérieur de sa bulle et mourir noyés."
POKEMON.tall = 1.8
POKEMON.weight = 82.0
POKEMON.hp = 134
POKEMON.type = {"water", "insect"}
POKEMON.species = "Pokémon Aquabulle"
POKEMON.defenses = {
    ["air"] = false,
    ["electrik"] = false,
    ["rock"] = false,
    ["ice"] = true,
    ["water"] = true,
    ["fight"] = true,
    ["ground"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

