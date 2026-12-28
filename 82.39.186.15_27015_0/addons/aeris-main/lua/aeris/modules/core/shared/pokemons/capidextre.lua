-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/capidextre.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "capidextre"
POKEMON.name = "Capidextre"
POKEMON.model = "models/aeris/pokemon/capidextre/capidextre.mdl"
POKEMON.description = "Ses queues jumelles sont si agiles et efficaces qu’il ne se sert que très rarement de ses bras."
POKEMON.tall = 1.2
POKEMON.weight = 20.3
POKEMON.hp = 138
POKEMON.type = "neutral"
POKEMON.species = "Pokémon Longqueue"
POKEMON.defenses = {
    ["fight"] = false,
    ["ghost"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

