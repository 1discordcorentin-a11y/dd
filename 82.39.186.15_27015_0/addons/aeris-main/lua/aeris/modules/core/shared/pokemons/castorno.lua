-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/castorno.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "castorno"
POKEMON.name = "Castorno"
POKEMON.model = "models/aeris/pokemon/castorno/castorno.mdl"
POKEMON.description = "Les digues insubmersibles qu’il construit font le bonheur des habitants proches."
POKEMON.tall = 1.0
POKEMON.weight = 31.5
POKEMON.hp = 140
POKEMON.type = {"neutral", "water"}
POKEMON.species = "Pokémon Castor"
POKEMON.defenses = {
    ["fight"] = false,
    ["electrik"] = false,
    ["plant"] = false,
    ["ghost"] = true,
    ["steel"] = true,
    ["water"] = true,
    ["ice"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

