-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/dinoclier.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "dinoclier"
POKEMON.name = "Dinoclier"
POKEMON.model = "models/aeris/pokemon/dinoclier/dinoclier.mdl"
POKEMON.description = "Il est si bien protégé qu’il peut déguster Baies et herbe fraîche sans craindre de prédateurs."
POKEMON.tall = 0.5
POKEMON.weight = 57.0
POKEMON.hp = 115
POKEMON.type = {"rock", "steel"}
POKEMON.species = "Pokémon Bouclier"
POKEMON.defenses = {
    ["fight"] = false,
    ["water"] = false,
    ["ground"] = false,
    ["poison"] = true,
    ["neutral"] = true,
    ["psychic"] = true,
    ["fairy"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

