-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/terraiste.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "terraiste"
POKEMON.name = "Terraiste"
POKEMON.model = "models/aeris/pokemon/terraiste/terraiste.mdl"
POKEMON.description = "Pas de description disponible."
POKEMON.tall = 1.8
POKEMON.weight = 223.0
POKEMON.hp = 165
POKEMON.type = {"poison", "ground"}
POKEMON.species = "Poissépine"
POKEMON.defenses = {
    ["ice"] = false,
    ["water"] = false,
    ["psychic"] = false,
    ["ground"] = false,
    ["electrik"] = true,
    ["poison"] = true,
    ["fairy"] = true,
    ["fight"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

