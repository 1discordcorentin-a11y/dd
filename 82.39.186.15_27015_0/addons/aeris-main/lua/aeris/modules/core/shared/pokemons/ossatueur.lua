-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/ossatueur.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "ossatueur"
POKEMON.name = "Ossatueur"
POKEMON.model = "models/aeris/pokemon/ossatueur/ossatueur.mdl"
POKEMON.description = "Ce Pokémon sauvage possède des os depuis sa naissance. Il s’en sert pour combattre avec dextérité."
POKEMON.tall = 1.0
POKEMON.weight = 45.0
POKEMON.hp = 130
POKEMON.type = "ground"
POKEMON.species = "Pokémon Gard’Os"
POKEMON.defenses = {
    ["plant"] = false,
    ["water"] = false,
    ["ice"] = false,
    ["electrik"] = true,
    ["poison"] = true,
    ["rock"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

