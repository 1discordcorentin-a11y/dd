-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/tarinorme.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "tarinorme"
POKEMON.name = "Tarinorme"
POKEMON.model = "models/aeris/pokemon/tarinorme/tarinorme.mdl"
POKEMON.description = "Il utilise sa force magnétique pour diriger trois petites unités appelées Mini-nez."
POKEMON.tall = 1.4
POKEMON.weight = 340.0
POKEMON.hp = 130
POKEMON.type = {"rock", "steel"}
POKEMON.species = "Pokémon Boussole"
POKEMON.defenses = {
    ["fight"] = false,
    ["water"] = false,
    ["ground"] = false,
    ["poison"] = true,
    ["neutral"] = true,
    ["psychic"] = true,
    ["fairy"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

