-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/lakmecygne.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "lakmecygne"
POKEMON.name = "Lakmécygne"
POKEMON.model = "models/aeris/pokemon/lakmecygne/lakmecygne.mdl"
POKEMON.description = "Ils se mettent à danser à la tombée de la nuit. Le Lakmécygne qui danse au centre est le chef de la troupe."
POKEMON.tall = 1.3
POKEMON.weight = 24.2
POKEMON.hp = 138
POKEMON.type = {"water", "air"}
POKEMON.species = "Pokémon Cygne"
POKEMON.defenses = {
    ["electrik"] = false,
    ["rock"] = false,
    ["ground"] = true,
    ["fight"] = true,
    ["water"] = true,
    ["insect"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

