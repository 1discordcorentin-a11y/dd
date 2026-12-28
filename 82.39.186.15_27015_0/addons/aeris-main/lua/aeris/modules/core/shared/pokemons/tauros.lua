-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/tauros.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "tauros"
POKEMON.name = "Tauros"
POKEMON.model = "models/aeris/pokemon/tauros/tauros.mdl"
POKEMON.description = "Après avoir choisi sa cible, il fonce dessus tête baissée. Il est réputé pour sa nature violente."
POKEMON.tall = 1.4
POKEMON.weight = 88.4
POKEMON.hp = 138
POKEMON.type = "neutral"
POKEMON.species = "Pokémon Buffle"
POKEMON.defenses = {
    ["fight"] = false,
    ["ghost"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

