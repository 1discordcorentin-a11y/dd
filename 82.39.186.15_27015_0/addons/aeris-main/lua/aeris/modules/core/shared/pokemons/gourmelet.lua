-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/gourmelet.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "gourmelet"
POKEMON.name = "Gourmelet"
POKEMON.model = "models/aeris/pokemon/gourmelet/gourmelet.mdl"
POKEMON.description = "Pas de description disponible."
POKEMON.tall = 0.5
POKEMON.weight = 10.2
POKEMON.hp = 127
POKEMON.type = "neutral"
POKEMON.species = "Pourceau"
POKEMON.defenses = {
    ["fight"] = false,
    ["ghost"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

