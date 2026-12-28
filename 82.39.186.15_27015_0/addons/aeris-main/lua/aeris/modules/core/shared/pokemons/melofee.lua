-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/melofee.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "melofee"
POKEMON.name = "Mélofée"
POKEMON.model = "models/aeris/swsh/melofee.mdl"
POKEMON.description = "On dit que ceux qui voient danser un groupe de Mélofée sous la pleine lune connaîtront un grand bonheur."
POKEMON.tall = 0.6
POKEMON.weight = 7.5
POKEMON.hp = 135
POKEMON.type = "fairy"
POKEMON.species = "Pokémon Fée"
POKEMON.defenses = {
    ["steel"] = false,
    ["poison"] = false,
    ["dragon"] = true,
    ["fight"] = true,
    ["insect"] = true,
    ["dark"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

