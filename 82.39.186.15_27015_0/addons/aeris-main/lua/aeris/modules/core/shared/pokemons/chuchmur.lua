-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/chuchmur.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "chuchmur"
POKEMON.name = "Chuchmur"
POKEMON.model = "models/aeris/pokemon/chuchmur/chuchmur.mdl"
POKEMON.description = "En temps normal, son cri est pareil à un murmure. Effrayé, il atteint le volume d’un avion à réaction."
POKEMON.tall = 0.6
POKEMON.weight = 16.3
POKEMON.hp = 132
POKEMON.type = "neutral"
POKEMON.species = "Pokémon Chuchoteur"
POKEMON.defenses = {
    ["fight"] = false,
    ["ghost"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

