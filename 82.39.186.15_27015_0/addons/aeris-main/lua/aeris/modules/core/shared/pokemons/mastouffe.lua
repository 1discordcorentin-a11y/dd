-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/mastouffe.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "mastouffe"
POKEMON.name = "Mastouffe"
POKEMON.model = "models/aeris/pokemon/mastouffe/mastouffe.mdl"
POKEMON.description = "Il sauve les gens bloqués dans les montagnes par des tempêtes de neige. Ses longs poils le protègent du froid."
POKEMON.tall = 1.2
POKEMON.weight = 61.0
POKEMON.hp = 142
POKEMON.type = "neutral"
POKEMON.species = "Pokémon Magnanime"
POKEMON.defenses = {
    ["fight"] = false,
    ["ghost"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

