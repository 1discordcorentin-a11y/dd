-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/paras.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "paras"
POKEMON.name = "Paras"
POKEMON.model = "models/aeris/pokemon/paras/paras.mdl"
POKEMON.description = "Des champignons appelés “tochukaso” poussent sur son dos. Ils évoluent avec le Paras hôte."
POKEMON.tall = 0.3
POKEMON.weight = 5.4
POKEMON.hp = 118
POKEMON.type = {"insect", "plant"}
POKEMON.species = "Pokémon Champignon"
POKEMON.defenses = {
    ["air"] = false,
    ["ice"] = false,
    ["poison"] = false,
    ["insect"] = false,
    ["ground"] = true,
    ["fight"] = true,
    ["electrik"] = true,
    ["water"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

