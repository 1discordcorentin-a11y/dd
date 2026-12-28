-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/queulorior.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "queulorior"
POKEMON.name = "Queulorior"
POKEMON.model = "models/aeris/pokemon/queulorior/queulorior.mdl"
POKEMON.description = "Il marque son territoire en maniant sa queue comme un pinceau. On dénombre plus de 5 000 marques."
POKEMON.tall = 1.2
POKEMON.weight = 58.0
POKEMON.hp = 128
POKEMON.type = "neutral"
POKEMON.species = "Pokémon Peintre"
POKEMON.defenses = {
    ["fight"] = false,
    ["ghost"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

