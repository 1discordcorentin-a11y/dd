-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/taupiqueur.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "taupiqueur"
POKEMON.name = "Taupiqueur"
POKEMON.model = "models/aeris/swsh/taupiqueur.mdl"
POKEMON.description = "Un Pokémon qui vit sous terre. Habitué aux souterrains, il fuit la lumière du jour."
POKEMON.tall = 0.2
POKEMON.weight = 0.8
POKEMON.hp = 105
POKEMON.type = "ground"
POKEMON.species = "Pokémon Taupe"
POKEMON.defenses = {
    ["plant"] = false,
    ["water"] = false,
    ["ice"] = false,
    ["electrik"] = true,
    ["poison"] = true,
    ["rock"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

