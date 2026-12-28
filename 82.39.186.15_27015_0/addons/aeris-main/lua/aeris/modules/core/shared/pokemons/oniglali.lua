-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/oniglali.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "oniglali"
POKEMON.name = "Oniglali"
POKEMON.model = "models/aeris/swsh/oniglali.mdl"
POKEMON.description = "Il empêche ses proies de prendre la fuite en gelant instantanément l’humidité de l’air."
POKEMON.tall = 1.5
POKEMON.weight = 256.5
POKEMON.hp = 140
POKEMON.type = "ice"
POKEMON.species = "Pokémon Face"
POKEMON.defenses = {
    ["fight"] = false,
    ["steel"] = false,
    ["fire"] = false,
    ["rock"] = false,
    ["ice"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

