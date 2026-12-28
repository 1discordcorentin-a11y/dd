-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/fouinar.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "fouinar"
POKEMON.name = "Fouinar"
POKEMON.model = "models/aeris/pokemon/fouinar/fouinar.mdl"
POKEMON.description = "La femelle s’enroule autour des petits pour les bercer. Il accule l’ennemi grâce à sa vitesse."
POKEMON.tall = 1.8
POKEMON.weight = 32.5
POKEMON.hp = 142
POKEMON.type = "neutral"
POKEMON.species = "Pokémon Allongé"
POKEMON.defenses = {
    ["fight"] = false,
    ["ghost"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

