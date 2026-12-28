-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/chaglam.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "chaglam"
POKEMON.name = "Chaglam"
POKEMON.model = "models/aeris/pokemon/chaglam/chaglam.mdl"
POKEMON.description = "Il a tendance à planter ses griffes dans le nez de son Dresseur s’il n’a pas été nourri à temps."
POKEMON.tall = 0.5
POKEMON.weight = 3.9
POKEMON.hp = 124
POKEMON.type = "neutral"
POKEMON.species = "Pokémon Chafouin"
POKEMON.defenses = {
    ["fight"] = false,
    ["ghost"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

