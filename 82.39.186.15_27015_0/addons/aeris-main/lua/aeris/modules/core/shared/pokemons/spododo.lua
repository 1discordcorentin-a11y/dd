-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/spododo.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "spododo"
POKEMON.name = "Spododo"
POKEMON.model = "models/aeris/swsh/spododo.mdl"
POKEMON.description = "Il répand des spores luminescentes qui clignotent autour de lui. Quiconque aperçoit ces lumières tombe dans un sommeil profond."
POKEMON.tall = 0.2
POKEMON.weight = 1.5
POKEMON.hp = 120
POKEMON.type = {"plant", "fairy"}
POKEMON.species = "Pokémon Luminescent"
POKEMON.defenses = {
    ["poison"] = false,
    ["ice"] = false,
    ["fire"] = false,
    ["air"] = false,
    ["dragon"] = true,
    ["dark"] = true,
    ["fight"] = true,
    ["water"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

