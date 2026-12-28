-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/pomdorochi.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "pomdorochi"
POKEMON.name = "Pomdorochi"
POKEMON.model = "models/aeris/pokemon/pomdorochi/pomdorochi.mdl"
POKEMON.description = "Pas de description disponible."
POKEMON.tall = 1.8
POKEMON.weight = 93.0
POKEMON.hp = 153
POKEMON.type = {"plant", "dragon"}
POKEMON.species = "Hydre Pomme"
POKEMON.defenses = {
    ["poison"] = false,
    ["fairy"] = false,
    ["ice"] = false,
    ["insect"] = false,
    ["plant"] = true,
    ["water"] = true,
    ["ground"] = true,
    ["electrik"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

