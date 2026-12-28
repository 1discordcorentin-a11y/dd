-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/scovilain.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "scovilain"
POKEMON.name = "Scovilain"
POKEMON.model = "models/aeris/pokemon/scovilain/scovilain.mdl"
POKEMON.description = "Pas de description disponible."
POKEMON.tall = 0.9
POKEMON.weight = 15.0
POKEMON.hp = 132
POKEMON.type = {"plant", "fire"}
POKEMON.species = "Habanero"
POKEMON.defenses = {
    ["poison"] = false,
    ["air"] = false,
    ["rock"] = false,
    ["plant"] = true,
    ["steel"] = true,
    ["electrik"] = true,
    ["fairy"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

