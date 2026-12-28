-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/gouroutan.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "gouroutan"
POKEMON.name = "Gouroutan"
POKEMON.model = "models/aeris/swsh/gouroutan.mdl"
POKEMON.description = "Célébré pour son intelligence exceptionnelle, ce Pokémon vous prendra de haut si vous débutez. À réserver aux Dresseurs aguerris."
POKEMON.tall = 1.5
POKEMON.weight = 76.0
POKEMON.hp = 145
POKEMON.type = {"neutral", "psychic"}
POKEMON.species = "Pokémon Grand Sage"
POKEMON.defenses = {
    ["insect"] = false,
    ["dark"] = false,
    ["ghost"] = true,
    ["psychic"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

