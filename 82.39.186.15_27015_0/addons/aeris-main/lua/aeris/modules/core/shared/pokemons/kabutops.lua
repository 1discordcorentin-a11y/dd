-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/kabutops.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "kabutops"
POKEMON.name = "Kabutops"
POKEMON.model = "models/aeris/pokemon/kabutops/kabutops.mdl"
POKEMON.description = "On pense que ce Pokémon est venu sur la terre ferme pour suivre l’évolution de ses proies."
POKEMON.tall = 1.3
POKEMON.weight = 40.5
POKEMON.hp = 130
POKEMON.type = {"rock", "water"}
POKEMON.species = "Pokémon Carapace"
POKEMON.defenses = {
    ["plant"] = false,
    ["electrik"] = false,
    ["fight"] = false,
    ["ground"] = false,
    ["air"] = true,
    ["ice"] = true,
    ["neutral"] = true,
    ["poison"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

