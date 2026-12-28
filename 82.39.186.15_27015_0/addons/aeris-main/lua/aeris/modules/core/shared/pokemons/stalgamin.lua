-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/stalgamin.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "stalgamin"
POKEMON.name = "Stalgamin"
POKEMON.model = "models/aeris/swsh/stalgamin.mdl"
POKEMON.description = "On dit que des groupes entiers de Stalgamin vivent en harmonie sous des feuilles gigantesques."
POKEMON.tall = 0.7
POKEMON.weight = 16.8
POKEMON.hp = 125
POKEMON.type = "ice"
POKEMON.species = "Pokémon Capuche"
POKEMON.defenses = {
    ["fight"] = false,
    ["steel"] = false,
    ["fire"] = false,
    ["rock"] = false,
    ["ice"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

