-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/nanmeouie.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "nanmeouie"
POKEMON.name = "Nanméouïe"
POKEMON.model = "models/aeris/pokemon/nanmeouie/nanmeouie.mdl"
POKEMON.description = "Il ausculte les gens avec ses antennes auriculaires pour juger de leurs émotions ou de leur santé."
POKEMON.tall = 1.1
POKEMON.weight = 31.0
POKEMON.hp = 152
POKEMON.type = "neutral"
POKEMON.species = "Pokémon Audition"
POKEMON.defenses = {
    ["fight"] = false,
    ["ghost"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

