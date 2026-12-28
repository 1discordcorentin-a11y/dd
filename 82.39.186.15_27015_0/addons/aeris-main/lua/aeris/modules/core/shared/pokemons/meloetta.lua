-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/meloetta.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "meloetta"
POKEMON.name = "Meloetta"
POKEMON.model = "models/aeris/pokemon/meloetta/meloetta.mdl"
POKEMON.description = "Sa voix si particulière lui permet de chanter des mélodies qui ensorcellent les gens et modifient leurs émotions."
POKEMON.tall = 0.6
POKEMON.weight = 6.5
POKEMON.hp = 150
POKEMON.type = {"neutral", "psychic"}
POKEMON.species = "Pokémon Mélodie"
POKEMON.defenses = {
    ["dark"] = false,
    ["insect"] = false,
    ["ghost"] = true,
    ["psychic"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

