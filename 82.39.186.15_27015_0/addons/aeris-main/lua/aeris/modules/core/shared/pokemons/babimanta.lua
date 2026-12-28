-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/babimanta.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "babimanta"
POKEMON.name = "Babimanta"
POKEMON.model = "models/aeris/swsh/babimanta.mdl"
POKEMON.description = "On organise des excursions pour le voir surfer sur les vagues au côté des Rémoraid."
POKEMON.tall = 1.0
POKEMON.weight = 65.0
POKEMON.hp = 122
POKEMON.type = {"water", "air"}
POKEMON.species = "Pokémon Cervolant"
POKEMON.defenses = {
    ["electrik"] = false,
    ["rock"] = false,
    ["ground"] = true,
    ["fight"] = true,
    ["water"] = true,
    ["insect"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

