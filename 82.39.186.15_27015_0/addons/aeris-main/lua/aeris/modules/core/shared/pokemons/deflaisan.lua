-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/deflaisan.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "deflaisan"
POKEMON.name = "Déflaisan"
POKEMON.model = "models/aeris/swsh/deflaisan.mdl"
POKEMON.description = "Le mâle intimide ses ennemis avec ses caroncules. La femelle vole mieux que le mâle."
POKEMON.tall = 1.2
POKEMON.weight = 29.0
POKEMON.hp = 140
POKEMON.type = {"neutral", "air"}
POKEMON.species = "Pokémon Fier"
POKEMON.defenses = {
    ["ice"] = false,
    ["electrik"] = false,
    ["rock"] = false,
    ["ground"] = true,
    ["ghost"] = true,
    ["plant"] = true,
    ["insect"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

