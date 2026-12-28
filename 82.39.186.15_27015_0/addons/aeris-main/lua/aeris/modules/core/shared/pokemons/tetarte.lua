-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/tetarte.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "tetarte"
POKEMON.name = "Têtarte"
POKEMON.model = "models/aeris/pokemon/tetarte/tetarte.mdl"
POKEMON.description = "La spirale qui orne son ventre ondule doucement. Celui qui la fixe est saisi d’une étrange torpeur."
POKEMON.tall = 1.0
POKEMON.weight = 20.0
POKEMON.hp = 132
POKEMON.type = "water"
POKEMON.species = "Pokémon Têtard"
POKEMON.defenses = {
    ["plant"] = false,
    ["electrik"] = false,
    ["steel"] = true,
    ["water"] = true,
    ["ice"] = true,
    ["fire"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

