-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/aspicot.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "aspicot"
POKEMON.name = "Aspicot"
POKEMON.model = "models/aeris/pokemon/aspicot/aspicot.mdl"
POKEMON.description = "Il mange chaque jour son poids en feuilles. Il utilise l’aiguillon sur sa tête pour repousser l’ennemi."
POKEMON.tall = 0.3
POKEMON.weight = 3.2
POKEMON.hp = 120
POKEMON.type = {"insect", "poison"}
POKEMON.species = "Pokémon Insectopic"
POKEMON.defenses = {
    ["fire"] = false,
    ["air"] = false,
    ["psychic"] = false,
    ["rock"] = false,
    ["poison"] = true,
    ["fairy"] = true,
    ["fight"] = true,
    ["insect"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

