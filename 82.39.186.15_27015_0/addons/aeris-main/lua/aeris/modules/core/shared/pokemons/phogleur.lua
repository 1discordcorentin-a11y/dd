-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/phogleur.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "phogleur"
POKEMON.name = "Phogleur"
POKEMON.model = "models/aeris/pokemon/phogleur/phogleur.mdl"
POKEMON.description = "Il fait souvent tourner des objets sur son museau pour connaître leur odeur et leur texture."
POKEMON.tall = 1.1
POKEMON.weight = 87.6
POKEMON.hp = 145
POKEMON.type = {"ice", "water"}
POKEMON.species = "Pokémon Roule Boule"
POKEMON.defenses = {
    ["fight"] = false,
    ["electrik"] = false,
    ["rock"] = false,
    ["plant"] = false,
    ["ice"] = true,
    ["water"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

