-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/couafarel.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "couafarel"
POKEMON.name = "Couafarel"
POKEMON.model = "models/aeris/pokemon/couafarel/couafarel.mdl"
POKEMON.description = "Si son abondante fourrure gagne à être toilettée, ce n’est pas qu’une question de style. En effet, cela lui permet également de se mouvoir plus librement."
POKEMON.tall = 1.2
POKEMON.weight = 28.0
POKEMON.hp = 138
POKEMON.type = "neutral"
POKEMON.species = "Pokémon Caniche"
POKEMON.defenses = {
    ["fight"] = false,
    ["ghost"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

