-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/betochef.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "betochef"
POKEMON.name = "Bétochef"
POKEMON.model = "models/aeris/swsh/betochef.mdl"
POKEMON.description = "On pense que la recette du ciment a été enseignée aux humains par un Bétochef il y a 2 000 ans."
POKEMON.tall = 1.4
POKEMON.weight = 87.0
POKEMON.hp = 152
POKEMON.type = "fight"
POKEMON.species = "Pokémon Costaud"
POKEMON.defenses = {
    ["psychic"] = false,
    ["air"] = false,
    ["fairy"] = false,
    ["insect"] = true,
    ["dark"] = true,
    ["rock"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

