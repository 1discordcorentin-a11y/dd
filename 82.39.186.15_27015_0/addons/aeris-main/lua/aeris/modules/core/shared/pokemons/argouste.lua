-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/argouste.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "argouste"
POKEMON.name = "Argouste"
POKEMON.model = "models/aeris/pokemon/argouste/argouste.mdl"
POKEMON.description = "Lorsqu’il est sur les traces d’une proie, ce Pokémon n’est pas du genre à abandonner. Sauf le soir, lorsqu’il tombe de sommeil."
POKEMON.tall = 0.7
POKEMON.weight = 14.2
POKEMON.hp = 144
POKEMON.type = "neutral"
POKEMON.species = "Pokémon Filature"
POKEMON.defenses = {
    ["fight"] = false,
    ["ghost"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

