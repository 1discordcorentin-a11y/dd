-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/leveinard.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "leveinard"
POKEMON.name = "Leveinard"
POKEMON.model = "models/aeris/pokemon/leveinard/leveinard.mdl"
POKEMON.description = "Ce Pokémon très serviable distribue ses œufs hautement nutritifs aux humains et Pokémon blessés."
POKEMON.tall = 1.1
POKEMON.weight = 34.6
POKEMON.hp = 225
POKEMON.type = "neutral"
POKEMON.species = "Pokémon Œuf"
POKEMON.defenses = {
    ["fight"] = false,
    ["ghost"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

