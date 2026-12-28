-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/goinfrex.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "goinfrex"
POKEMON.name = "Goinfrex"
POKEMON.model = "models/aeris/swsh/goinfrex.mdl"
POKEMON.description = "Obnubilé par sa quête incessante de nourriture, il oublie parfois qu’il en a caché dans sa fourrure."
POKEMON.tall = 0.6
POKEMON.weight = 105.0
POKEMON.hp = 168
POKEMON.type = "neutral"
POKEMON.species = "Pokémon Goinfre"
POKEMON.defenses = {
    ["fight"] = false,
    ["ghost"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

