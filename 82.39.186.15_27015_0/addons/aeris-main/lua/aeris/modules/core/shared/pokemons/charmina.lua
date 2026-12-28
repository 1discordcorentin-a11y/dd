-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/charmina.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "charmina"
POKEMON.name = "Charmina"
POKEMON.model = "models/aeris/pokemon/charmina/charmina.mdl"
POKEMON.description = "Le jeûne lui permet de concentrer son esprit au point de déceler l’aura de ses adversaires."
POKEMON.tall = 1.3
POKEMON.weight = 31.5
POKEMON.hp = 130
POKEMON.type = {"fight", "psychic"}
POKEMON.species = "Pokémon Méditation"
POKEMON.defenses = {
    ["air"] = false,
    ["fairy"] = false,
    ["ghost"] = false,
    ["fight"] = true,
    ["rock"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

