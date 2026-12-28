-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/manglouton.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "manglouton"
POKEMON.name = "Manglouton"
POKEMON.model = "models/aeris/pokemon/manglouton/manglouton.mdl"
POKEMON.description = "Avec ses crocs acérés, il ne peut s’empêcher de mordre tout ce qui bouge. Il fut introduit à Alola il y a longtemps, depuis une autre région."
POKEMON.tall = 0.4
POKEMON.weight = 6.0
POKEMON.hp = 124
POKEMON.type = "neutral"
POKEMON.species = "Pokémon Patrouille"
POKEMON.defenses = {
    ["fight"] = false,
    ["ghost"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

