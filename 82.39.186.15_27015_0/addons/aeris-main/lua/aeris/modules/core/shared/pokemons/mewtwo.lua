-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/mewtwo.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "mewtwo"
POKEMON.name = "Mewtwo"
POKEMON.model = "models/aeris/swsh/mewtwo.mdl"
POKEMON.description = "Un Pokémon conçu en réorganisant les gènes de Mew. On raconte qu’il s’agit du Pokémon le plus féroce."
POKEMON.tall = 2.0
POKEMON.weight = 122.0
POKEMON.hp = 153
POKEMON.type = "psychic"
POKEMON.species = "Pokémon Génétique"
POKEMON.defenses = {
    ["ghost"] = false,
    ["dark"] = false,
    ["insect"] = false,
    ["fight"] = true,
    ["psychic"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

