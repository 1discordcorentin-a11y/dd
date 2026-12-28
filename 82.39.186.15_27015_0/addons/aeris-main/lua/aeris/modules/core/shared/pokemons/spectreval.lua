-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/spectreval.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "spectreval"
POKEMON.name = "Spectreval"
POKEMON.model = "models/aeris/pokemon/spectreval/spectreval.mdl"
POKEMON.description = "Il se sert de tous ses sens pour se repérer, sauf celui de la vue. Un coup de ses sabots suffirait à séparer l’âme du corps de sa cible."
POKEMON.tall = 2.0
POKEMON.weight = 44.5
POKEMON.hp = 150
POKEMON.type = "ghost"
POKEMON.species = "Pokémon Cheval Vif"
POKEMON.defenses = {
    ["dark"] = false,
    ["ghost"] = false,
    ["fight"] = true,
    ["neutral"] = true,
    ["poison"] = true,
    ["insect"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

