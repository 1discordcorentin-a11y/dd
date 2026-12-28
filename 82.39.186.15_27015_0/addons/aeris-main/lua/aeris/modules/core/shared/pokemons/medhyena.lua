-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/medhyena.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "medhyena"
POKEMON.name = "Medhyèna"
POKEMON.model = "models/aeris/pokemon/medhyena/medhyena.mdl"
POKEMON.description = "Un Pokémon très obstiné qui poursuit sa proie jusqu’à ce qu’elle soit épuisée."
POKEMON.tall = 0.5
POKEMON.weight = 13.6
POKEMON.hp = 118
POKEMON.type = "dark"
POKEMON.species = "Pokémon Morsure"
POKEMON.defenses = {
    ["fight"] = false,
    ["insect"] = false,
    ["fairy"] = false,
    ["psychic"] = true,
    ["dark"] = true,
    ["ghost"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

