-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/scorvol.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "scorvol"
POKEMON.name = "Scorvol"
POKEMON.model = "models/aeris/pokemon/scorvol/scorvol.mdl"
POKEMON.description = "Le plus petit courant d’air peut lui donner assez d’élan pour faire le tour du monde sans un coup d’aile."
POKEMON.tall = 2.0
POKEMON.weight = 42.5
POKEMON.hp = 138
POKEMON.type = {"ground", "air"}
POKEMON.species = "Pokémon Scorpicroc"
POKEMON.defenses = {
    ["ice"] = false,
    ["water"] = false,
    ["ground"] = true,
    ["electrik"] = true,
    ["fight"] = true,
    ["poison"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

