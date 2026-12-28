-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/azumarill.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "azumarill"
POKEMON.name = "Azumarill"
POKEMON.model = "models/aeris/pokemon/azumarill/azumarill.mdl"
POKEMON.description = "Ses poumons peuvent contenir assez d’air pour lui permettre de passer une journée sous l’eau."
POKEMON.tall = 0.8
POKEMON.weight = 28.5
POKEMON.hp = 150
POKEMON.type = {"water", "fairy"}
POKEMON.species = "Pokémon Aqualapin"
POKEMON.defenses = {
    ["poison"] = false,
    ["electrik"] = false,
    ["plant"] = false,
    ["dragon"] = true,
    ["ice"] = true,
    ["fight"] = true,
    ["insect"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

