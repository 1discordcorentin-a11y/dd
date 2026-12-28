-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/flotajou.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "flotajou"
POKEMON.name = "Flotajou"
POKEMON.model = "models/aeris/pokemon/flotajou/flotajou.mdl"
POKEMON.description = "L’eau contenue dans la mèche sur sa tête est pleine de nutriments. Elle fait pousser les plantes avec vigueur."
POKEMON.tall = 0.6
POKEMON.weight = 13.5
POKEMON.hp = 125
POKEMON.type = "water"
POKEMON.species = "Pokémon Jet d’Eau"
POKEMON.defenses = {
    ["plant"] = false,
    ["electrik"] = false,
    ["steel"] = true,
    ["water"] = true,
    ["ice"] = true,
    ["fire"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

