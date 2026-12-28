-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/roussil.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "roussil"
POKEMON.name = "Roussil"
POKEMON.model = "models/aeris/pokemon/roussil/roussil.mdl"
POKEMON.description = "Il allume la branche plantée dans sa queue en la frottant contre son pelage et s’en sert au combat."
POKEMON.tall = 1.0
POKEMON.weight = 14.5
POKEMON.hp = 130
POKEMON.type = "fire"
POKEMON.species = "Pokémon Renard"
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

