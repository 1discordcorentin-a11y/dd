-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/farigiraf.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "farigiraf"
POKEMON.name = "Farigiraf"
POKEMON.model = "models/aeris/pokemon/farigiraf/farigiraf.mdl"
POKEMON.description = "Pas de description disponible."
POKEMON.tall = 3.2
POKEMON.weight = 160.0
POKEMON.hp = 160
POKEMON.type = {"neutral", "psychic"}
POKEMON.species = "Long-Cou"
POKEMON.defenses = {
    ["dark"] = false,
    ["insect"] = false,
    ["ghost"] = true,
    ["psychic"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

