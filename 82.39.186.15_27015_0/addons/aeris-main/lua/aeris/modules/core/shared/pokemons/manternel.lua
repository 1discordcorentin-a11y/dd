-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/manternel.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "manternel"
POKEMON.name = "Manternel"
POKEMON.model = "models/aeris/pokemon/manternel/manternel.mdl"
POKEMON.description = "Quand il trouve de petits Pokémon, il leur coud des vêtements de feuilles en utilisant ses coupoirs et son fil adhésif."
POKEMON.tall = 1.2
POKEMON.weight = 20.5
POKEMON.hp = 138
POKEMON.type = {"insect", "plant"}
POKEMON.species = "Pokémon Précepteur"
POKEMON.defenses = {
    ["poison"] = false,
    ["ice"] = false,
    ["insect"] = false,
    ["fire"] = false,
    ["fight"] = true,
    ["water"] = true,
    ["ground"] = true,
    ["electrik"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

