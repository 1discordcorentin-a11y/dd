-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/smogo.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "smogo"
POKEMON.name = "Smogo"
POKEMON.model = "models/aeris/swsh/smogo.mdl"
POKEMON.description = "Il flotte en retenant des gaz plus légers que l’air. Ceux-ci sont explosifs, en plus d’être fétides."
POKEMON.tall = 0.6
POKEMON.weight = 1.0
POKEMON.hp = 120
POKEMON.type = "poison"
POKEMON.species = "Pokémon Gaz Mortel"
POKEMON.defenses = {
    ["psychic"] = false,
    ["ground"] = false,
    ["poison"] = true,
    ["fairy"] = true,
    ["fight"] = true,
    ["insect"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

