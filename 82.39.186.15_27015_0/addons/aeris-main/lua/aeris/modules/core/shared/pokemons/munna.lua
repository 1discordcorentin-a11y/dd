-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/munna.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "munna"
POKEMON.name = "Munna"
POKEMON.model = "models/aeris/swsh/munna.mdl"
POKEMON.description = "Quand Munna mange un rêve, celui-ci est aussitôt oublié par le rêveur. Il lévite en permanence."
POKEMON.tall = 0.6
POKEMON.weight = 23.3
POKEMON.hp = 138
POKEMON.type = "psychic"
POKEMON.species = "Pokémon Mangerêve"
POKEMON.defenses = {
    ["ghost"] = false,
    ["dark"] = false,
    ["insect"] = false,
    ["fight"] = true,
    ["psychic"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

