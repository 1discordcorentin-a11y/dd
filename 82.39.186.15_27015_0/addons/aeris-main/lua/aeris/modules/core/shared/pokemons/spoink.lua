-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/spoink.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "spoink"
POKEMON.name = "Spoink"
POKEMON.model = "models/aeris/pokemon/spoink/spoink.mdl"
POKEMON.description = "Il utilise sa queue comme un ressort et bondit partout. Chaque nouveau choc fait battre son cœur."
POKEMON.tall = 0.7
POKEMON.weight = 30.6
POKEMON.hp = 130
POKEMON.type = "psychic"
POKEMON.species = "Pokémon Rebond"
POKEMON.defenses = {
    ["ghost"] = false,
    ["dark"] = false,
    ["insect"] = false,
    ["fight"] = true,
    ["psychic"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

