-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/parecool.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "parecool"
POKEMON.name = "Parecool"
POKEMON.model = "models/aeris/pokemon/parecool/parecool.mdl"
POKEMON.description = "Il passe le plus clair de son temps affalé. Rien qu’à le voir, on a envie de bâiller."
POKEMON.tall = 0.8
POKEMON.weight = 24.0
POKEMON.hp = 130
POKEMON.type = "neutral"
POKEMON.species = "Pokémon Flâneur"
POKEMON.defenses = {
    ["fight"] = false,
    ["ghost"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

