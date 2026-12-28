-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/parasect.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "parasect"
POKEMON.name = "Parasect"
POKEMON.model = "models/aeris/pokemon/parasect/parasect.mdl"
POKEMON.description = "Un champignon parasite plus gros que Parasect contrôle son corps. Il répand des spores empoisonnées."
POKEMON.tall = 1.0
POKEMON.weight = 29.5
POKEMON.hp = 130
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

