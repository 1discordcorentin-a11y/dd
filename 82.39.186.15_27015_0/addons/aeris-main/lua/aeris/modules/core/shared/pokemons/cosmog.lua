-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/cosmog.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "cosmog"
POKEMON.name = "Cosmog"
POKEMON.model = "models/aeris/swsh/cosmog.mdl"
POKEMON.description = "Il vient d’un autre univers. Son corps gazeux est si léger que la moindre brise peut l’emporter."
POKEMON.tall = 0.2
POKEMON.weight = 0.1
POKEMON.hp = 122
POKEMON.type = "psychic"
POKEMON.species = "Pokémon Nébuleuse"
POKEMON.defenses = {
    ["ghost"] = false,
    ["dark"] = false,
    ["insect"] = false,
    ["fight"] = true,
    ["psychic"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

