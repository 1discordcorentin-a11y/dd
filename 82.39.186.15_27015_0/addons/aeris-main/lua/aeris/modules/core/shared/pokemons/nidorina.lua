-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/nidorina.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "nidorina"
POKEMON.name = "Nidorina"
POKEMON.model = "models/aeris/pokemon/nidorina/nidorina.mdl"
POKEMON.description = "Ce Pokémon dresse ses piquants en cas de danger. Ils poussent moins vite que ceux de Nidorino."
POKEMON.tall = 0.8
POKEMON.weight = 20.0
POKEMON.hp = 135
POKEMON.type = "poison"
POKEMON.species = "Pokémon Vénépic"
POKEMON.defenses = {
    ["psychic"] = false,
    ["ground"] = false,
    ["poison"] = true,
    ["fight"] = true,
    ["insect"] = true,
    ["fairy"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

