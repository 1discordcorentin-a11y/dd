-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/gloupti.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "gloupti"
POKEMON.name = "Gloupti"
POKEMON.model = "models/aeris/pokemon/gloupti/gloupti.mdl"
POKEMON.description = "Il est principalement composé d’un estomac dont les sucs digestifs dissolvent tout ce qu’il avale."
POKEMON.tall = 0.4
POKEMON.weight = 10.3
POKEMON.hp = 135
POKEMON.type = "poison"
POKEMON.species = "Pokémon Estomac"
POKEMON.defenses = {
    ["psychic"] = false,
    ["ground"] = false,
    ["poison"] = true,
    ["fairy"] = true,
    ["fight"] = true,
    ["insect"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

