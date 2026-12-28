-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/ortide.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "ortide"
POKEMON.name = "Ortide"
POKEMON.model = "models/aeris/swsh/ortide.mdl"
POKEMON.description = "L’odeur du nectar de sa bouche est si répugnante qu’elle agresse les narines à deux kilomètres."
POKEMON.tall = 0.8
POKEMON.weight = 8.6
POKEMON.hp = 130
POKEMON.type = {"plant", "poison"}
POKEMON.species = "Pokémon Racine"
POKEMON.defenses = {
    ["ice"] = false,
    ["fire"] = false,
    ["air"] = false,
    ["psychic"] = false,
    ["fairy"] = true,
    ["fight"] = true,
    ["water"] = true,
    ["electrik"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

