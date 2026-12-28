-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/moyade.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "moyade"
POKEMON.name = "Moyade"
POKEMON.model = "models/aeris/swsh/moyade.mdl"
POKEMON.description = "Les bateaux qui s’aventurent sur son territoire coulent, et Moyade aspire l’énergie vitale des marins."
POKEMON.tall = 2.2
POKEMON.weight = 135.0
POKEMON.hp = 150
POKEMON.type = {"water", "ghost"}
POKEMON.species = "Pokémon Flottaison"
POKEMON.defenses = {
    ["plant"] = false,
    ["electrik"] = false,
    ["dark"] = false,
    ["ghost"] = false,
    ["fight"] = true,
    ["neutral"] = true,
    ["poison"] = true,
    ["ice"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

