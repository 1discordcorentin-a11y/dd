-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/tenefix.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "tenefix"
POKEMON.name = "Ténéfix"
POKEMON.model = "models/aeris/swsh/tenefix.mdl"
POKEMON.description = "À force de manger des gemmes, les yeux de ce Pokémon des grottes obscures sont devenus des joyaux."
POKEMON.tall = 0.5
POKEMON.weight = 11.0
POKEMON.hp = 125
POKEMON.type = {"dark", "ghost"}
POKEMON.species = "Pokémon Obscurité"
POKEMON.defenses = {
    ["fairy"] = false,
    ["fight"] = true,
    ["neutral"] = true,
    ["psychic"] = true,
    ["poison"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

