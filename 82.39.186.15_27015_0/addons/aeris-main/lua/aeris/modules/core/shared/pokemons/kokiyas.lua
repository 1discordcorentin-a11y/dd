-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/kokiyas.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "kokiyas"
POKEMON.name = "Kokiyas"
POKEMON.model = "models/aeris/swsh/kokiyas.mdl"
POKEMON.description = "Il nage à reculons en ouvrant et en refermant ses deux coquilles. Il laisse traîner sa large langue."
POKEMON.tall = 0.3
POKEMON.weight = 4.0
POKEMON.hp = 115
POKEMON.type = "water"
POKEMON.species = "Pokémon Bivalve"
POKEMON.defenses = {
    ["plant"] = false,
    ["electrik"] = false,
    ["steel"] = true,
    ["water"] = true,
    ["ice"] = true,
    ["fire"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

