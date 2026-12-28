-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/tapatoes.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "tapatoes"
POKEMON.name = "Tapatoès"
POKEMON.model = "models/aeris/pokemon/tapatoes/tapatoes.mdl"
POKEMON.description = "Pas de description disponible."
POKEMON.tall = 0.6
POKEMON.weight = 2.4
POKEMON.hp = 141
POKEMON.type = {"neutral", "air"}
POKEMON.species = "Perroquet"
POKEMON.defenses = {
    ["ice"] = false,
    ["electrik"] = false,
    ["rock"] = false,
    ["ground"] = true,
    ["ghost"] = true,
    ["plant"] = true,
    ["insect"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

