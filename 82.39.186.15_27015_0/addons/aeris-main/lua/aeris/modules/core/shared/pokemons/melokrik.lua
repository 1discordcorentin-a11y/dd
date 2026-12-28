-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/melokrik.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "melokrik"
POKEMON.name = "Mélokrik"
POKEMON.model = "models/aeris/pokemon/melokrik/melokrik.mdl"
POKEMON.description = "Ses cris sont tellement variés qu’il existe un village où on organise des concours en leur honneur."
POKEMON.tall = 1.0
POKEMON.weight = 25.5
POKEMON.hp = 138
POKEMON.type = "insect"
POKEMON.species = "Pokémon Criquet"
POKEMON.defenses = {
    ["fire"] = false,
    ["air"] = false,
    ["rock"] = false,
    ["fight"] = true,
    ["ground"] = true,
    ["plant"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

