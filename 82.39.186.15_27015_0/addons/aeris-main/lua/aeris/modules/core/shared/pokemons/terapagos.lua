-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/terapagos.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "terapagos"
POKEMON.name = "Terapagos"
POKEMON.model = "models/aeris/pokemon/terapagos/terapagos.mdl"
POKEMON.description = "Pas de description disponible."
POKEMON.tall = 0.2
POKEMON.weight = 6.5
POKEMON.hp = 145
POKEMON.type = "neutral"
POKEMON.species = "Téracristal"
POKEMON.defenses = {
    ["fight"] = false,
    ["ghost"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

