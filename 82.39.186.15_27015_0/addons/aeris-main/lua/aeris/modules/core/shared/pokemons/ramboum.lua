-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/ramboum.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "ramboum"
POKEMON.name = "Ramboum"
POKEMON.model = "models/aeris/pokemon/ramboum/ramboum.mdl"
POKEMON.description = "L’onde de choc provoquée par son cri peut renverser un camion. Il trépigne pour augmenter sa force."
POKEMON.tall = 1.0
POKEMON.weight = 40.5
POKEMON.hp = 142
POKEMON.type = "neutral"
POKEMON.species = "Pokémon Grosse Voix"
POKEMON.defenses = {
    ["fight"] = false,
    ["ghost"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

