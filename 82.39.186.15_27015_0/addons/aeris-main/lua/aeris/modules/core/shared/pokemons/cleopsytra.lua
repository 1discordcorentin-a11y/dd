-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/cleopsytra.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "cleopsytra"
POKEMON.name = "Cléopsytra"
POKEMON.model = "models/aeris/pokemon/cleopsytra/cleopsytra.mdl"
POKEMON.description = "Pas de description disponible."
POKEMON.tall = 1.9
POKEMON.weight = 90.0
POKEMON.hp = 148
POKEMON.type = "psychic"
POKEMON.species = "Autruche"
POKEMON.defenses = {
    ["insect"] = false,
    ["dark"] = false,
    ["ghost"] = false,
    ["fight"] = true,
    ["psychic"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

