-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/archeomire.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "archeomire"
POKEMON.name = "Archéomire"
POKEMON.model = "models/aeris/swsh/archeomire.mdl"
POKEMON.description = "Certains scientifiques soutiennent que ce Pokémon était jadis aussi réfléchissant qu’un miroir."
POKEMON.tall = 0.5
POKEMON.weight = 60.5
POKEMON.hp = 128
POKEMON.type = {"steel", "psychic"}
POKEMON.species = "Pokémon Bronze"
POKEMON.defenses = {
    ["fire"] = false,
    ["ground"] = false,
    ["dark"] = false,
    ["ghost"] = false,
    ["poison"] = true,
    ["neutral"] = true,
    ["psychic"] = true,
    ["fairy"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

