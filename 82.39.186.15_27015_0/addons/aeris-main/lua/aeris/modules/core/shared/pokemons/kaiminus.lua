-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/kaiminus.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "kaiminus"
POKEMON.name = "Kaiminus"
POKEMON.model = "models/aeris/pokemon/kaiminus/kaiminus.mdl"
POKEMON.description = "Il broie tout ce qu’il trouve avec ses mâchoires puissantes. Même son Dresseur doit s’en méfier."
POKEMON.tall = 0.6
POKEMON.weight = 9.5
POKEMON.hp = 125
POKEMON.type = "water"
POKEMON.species = "Pokémon Mâchoire"
POKEMON.defenses = {
    ["plant"] = false,
    ["electrik"] = false,
    ["steel"] = true,
    ["water"] = true,
    ["ice"] = true,
    ["fire"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

