-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/raikou.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "raikou"
POKEMON.name = "Raikou"
POKEMON.model = "models/aeris/pokemon/raikou/raikou.mdl"
POKEMON.description = "On prétend qu’il est tombé avec la foudre. Il peut lancer des éclairs grâce aux nuages sur son dos."
POKEMON.tall = 1.9
POKEMON.weight = 178.0
POKEMON.hp = 145
POKEMON.type = "electrik"
POKEMON.species = "Pokémon Foudre"
POKEMON.defenses = {
    ["ground"] = false,
    ["air"] = true,
    ["electrik"] = true,
    ["steel"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

