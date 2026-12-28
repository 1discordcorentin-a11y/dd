-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/osselait.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "osselait"
POKEMON.name = "Osselait"
POKEMON.model = "models/aeris/pokemon/osselait/osselait.mdl"
POKEMON.description = "Il pleure en pensant à sa mère disparue, et ses larmes résonnent dans son crâne creux."
POKEMON.tall = 0.4
POKEMON.weight = 6.5
POKEMON.hp = 125
POKEMON.type = "ground"
POKEMON.species = "Pokémon Solitaire"
POKEMON.defenses = {
    ["plant"] = false,
    ["water"] = false,
    ["ice"] = false,
    ["electrik"] = true,
    ["poison"] = true,
    ["rock"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

