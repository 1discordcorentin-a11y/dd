-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/ponyta.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "ponyta"
POKEMON.name = "Ponyta"
POKEMON.model = "models/aeris/swsh/ponyta.mdl"
POKEMON.description = "Chancelantes à la naissance, ses pattes deviennent très vite sûres et solides à force de galoper."
POKEMON.tall = 1.0
POKEMON.weight = 30.0
POKEMON.hp = 125
POKEMON.type = "fire"
POKEMON.species = "Pokémon Cheval Feu"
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

