-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/cizayox.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "cizayox"
POKEMON.name = "Cizayox"
POKEMON.model = "models/aeris/pokemon/cizayox/cizayox.mdl"
POKEMON.description = "Les yeux sur ses pinces servent à intimider l’ennemi avant de passer à l’attaque."
POKEMON.tall = 1.8
POKEMON.weight = 118.0
POKEMON.hp = 135
POKEMON.type = {"insect", "steel"}
POKEMON.species = "Pokémon Pince"
POKEMON.defenses = {
    ["fire"] = false,
    ["poison"] = true,
    ["neutral"] = true,
    ["psychic"] = true,
    ["fairy"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

