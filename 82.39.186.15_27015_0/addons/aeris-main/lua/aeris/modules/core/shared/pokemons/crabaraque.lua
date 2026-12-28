-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/crabaraque.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "crabaraque"
POKEMON.name = "Crabaraque"
POKEMON.model = "models/aeris/swsh/crabaraque.mdl"
POKEMON.description = "Entre eux, les querelles de territoire sont fréquentes et violentes. Celui qui se fait briser son rocher a perdu."
POKEMON.tall = 1.4
POKEMON.weight = 200.0
POKEMON.hp = 135
POKEMON.type = {"insect", "rock"}
POKEMON.species = "Pokémon Lapidicole"
POKEMON.defenses = {
    ["steel"] = false,
    ["water"] = false,
    ["rock"] = false,
    ["neutral"] = true,
    ["poison"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

