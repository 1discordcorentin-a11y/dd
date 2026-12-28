-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/charkos.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "charkos"
POKEMON.name = "Charkos"
POKEMON.model = "models/aeris/pokemon/charkos/charkos.mdl"
POKEMON.description = "Quand deux Charkos se rentrent dedans, leur crâne extrêmement épais les empêche de s’assommer."
POKEMON.tall = 1.6
POKEMON.weight = 102.5
POKEMON.hp = 148
POKEMON.type = "rock"
POKEMON.species = "Pokémon Coud’Boule"
POKEMON.defenses = {
    ["fight"] = false,
    ["water"] = false,
    ["ground"] = false,
    ["steel"] = false,
    ["neutral"] = true,
    ["poison"] = true,
    ["air"] = true,
    ["fire"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

