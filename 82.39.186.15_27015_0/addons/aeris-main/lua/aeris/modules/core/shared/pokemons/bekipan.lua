-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/bekipan.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "bekipan"
POKEMON.name = "Bekipan"
POKEMON.model = "models/aeris/swsh/bekipan.mdl"
POKEMON.description = "Ce messager du ciel transporte petits Pokémon et œufs dans son bec en toute sécurité."
POKEMON.tall = 1.2
POKEMON.weight = 28.0
POKEMON.hp = 130
POKEMON.type = {"water", "air"}
POKEMON.species = "Pokémon Oiseaudo"
POKEMON.defenses = {
    ["electrik"] = false,
    ["rock"] = false,
    ["ground"] = true,
    ["fight"] = true,
    ["water"] = true,
    ["insect"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

