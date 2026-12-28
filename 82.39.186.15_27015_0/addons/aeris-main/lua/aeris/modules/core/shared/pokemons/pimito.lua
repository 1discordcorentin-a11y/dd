-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/pimito.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "pimito"
POKEMON.name = "Pimito"
POKEMON.model = "models/aeris/pokemon/pimito/pimito.mdl"
POKEMON.description = "Pas de description disponible."
POKEMON.tall = 0.3
POKEMON.weight = 3.0
POKEMON.hp = 125
POKEMON.type = "plant"
POKEMON.species = "Habanero"
POKEMON.defenses = {
    ["poison"] = false,
    ["ice"] = false,
    ["insect"] = false,
    ["air"] = false,
    ["plant"] = true,
    ["water"] = true,
    ["ground"] = true,
    ["electrik"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

