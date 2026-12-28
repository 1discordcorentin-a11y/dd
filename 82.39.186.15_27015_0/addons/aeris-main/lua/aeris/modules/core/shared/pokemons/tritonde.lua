-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/tritonde.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "tritonde"
POKEMON.name = "Tritonde"
POKEMON.model = "models/aeris/swsh/tritonde.mdl"
POKEMON.description = "Il prévient ses camarades du danger en faisant vibrer ses joues pour générer un signal d’alarme très aigu."
POKEMON.tall = 0.5
POKEMON.weight = 4.5
POKEMON.hp = 125
POKEMON.type = "water"
POKEMON.species = "Pokémon Têtard"
POKEMON.defenses = {
    ["plant"] = false,
    ["electrik"] = false,
    ["steel"] = true,
    ["water"] = true,
    ["ice"] = true,
    ["fire"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

