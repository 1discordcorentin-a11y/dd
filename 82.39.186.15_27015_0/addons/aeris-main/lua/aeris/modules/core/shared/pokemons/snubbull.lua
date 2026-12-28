-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/snubbull.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "snubbull"
POKEMON.name = "Snubbull"
POKEMON.model = "models/aeris/pokemon/snubbull/snubbull.mdl"
POKEMON.description = "Son visage horrible fait fuir les petits Pokémon. Par contre, les femmes le trouvent mignon."
POKEMON.tall = 0.6
POKEMON.weight = 7.8
POKEMON.hp = 130
POKEMON.type = "fairy"
POKEMON.species = "Pokémon Fée"
POKEMON.defenses = {
    ["steel"] = false,
    ["poison"] = false,
    ["dragon"] = true,
    ["fight"] = true,
    ["insect"] = true,
    ["dark"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

