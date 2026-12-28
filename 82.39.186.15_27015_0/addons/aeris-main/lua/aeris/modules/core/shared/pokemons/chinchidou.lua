-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/chinchidou.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "chinchidou"
POKEMON.name = "Chinchidou"
POKEMON.model = "models/aeris/swsh/chinchidou.mdl"
POKEMON.description = "Ils se saluent en se caressant mutuellement le corps avec la queue, qu’ils gardent toujours immaculée."
POKEMON.tall = 0.4
POKEMON.weight = 5.8
POKEMON.hp = 128
POKEMON.type = "neutral"
POKEMON.species = "Pokémon Chinchilla"
POKEMON.defenses = {
    ["fight"] = false,
    ["ghost"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

