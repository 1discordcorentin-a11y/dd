-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/teddiursa.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "teddiursa"
POKEMON.name = "Teddiursa"
POKEMON.model = "models/aeris/pokemon/teddiursa/teddiursa.mdl"
POKEMON.description = "Il baigne ses griffes dans le miel  pour les lécher. Chaque paire de pattes a un goût unique."
POKEMON.tall = 0.6
POKEMON.weight = 8.8
POKEMON.hp = 130
POKEMON.type = "neutral"
POKEMON.species = "Pokémon Mini Ours"
POKEMON.defenses = {
    ["fight"] = false,
    ["ghost"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

