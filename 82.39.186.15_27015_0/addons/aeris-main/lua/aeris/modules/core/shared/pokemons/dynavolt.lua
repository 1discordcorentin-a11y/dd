-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/dynavolt.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "dynavolt"
POKEMON.name = "Dynavolt"
POKEMON.model = "models/aeris/swsh/dynavolt.mdl"
POKEMON.description = "Il améliore ses réflexes en stimulant ses muscles grâce à l’électricité dans sa fourrure."
POKEMON.tall = 0.6
POKEMON.weight = 15.2
POKEMON.hp = 120
POKEMON.type = "electrik"
POKEMON.species = "Pokémon Orage"
POKEMON.defenses = {
    ["ground"] = false,
    ["steel"] = true,
    ["electrik"] = true,
    ["air"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

