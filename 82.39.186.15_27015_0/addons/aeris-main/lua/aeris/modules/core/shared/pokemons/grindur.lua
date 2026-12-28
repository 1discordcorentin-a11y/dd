-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/grindur.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "grindur"
POKEMON.name = "Grindur"
POKEMON.model = "models/aeris/swsh/grindur.mdl"
POKEMON.description = "Quand il sent un danger, il réagit en projetant toutes ses épines d’un coup et s’enfuit en roulant sur lui-même."
POKEMON.tall = 0.6
POKEMON.weight = 18.8
POKEMON.hp = 122
POKEMON.type = {"plant", "steel"}
POKEMON.species = "Pokémon Graine Épine"
POKEMON.defenses = {
    ["fight"] = false,
    ["fire"] = false,
    ["poison"] = true,
    ["neutral"] = true,
    ["psychic"] = true,
    ["fairy"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

