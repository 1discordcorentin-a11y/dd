-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/typhlosion.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "typhlosion"
POKEMON.name = "Typhlosion"
POKEMON.model = "models/aeris/pokemon/typhlosion/typhlosion.mdl"
POKEMON.description = "Il attaque en projetant des flammes. Il se dissimule derrière les vagues de chaleur qu’il produit."
POKEMON.tall = 1.7
POKEMON.weight = 79.5
POKEMON.hp = 139
POKEMON.type = "fire"
POKEMON.species = "Pokémon Volcan"
POKEMON.defenses = {
    ["rock"] = false,
    ["water"] = false,
    ["ground"] = false,
    ["ice"] = true,
    ["steel"] = true,
    ["insect"] = true,
    ["fire"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

