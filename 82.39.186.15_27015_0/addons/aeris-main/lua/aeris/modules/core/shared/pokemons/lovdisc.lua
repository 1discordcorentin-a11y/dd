-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/lovdisc.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "lovdisc"
POKEMON.name = "Lovdisc"
POKEMON.model = "models/aeris/pokemon/lovdisc/lovdisc.mdl"
POKEMON.description = "Un habitant des mers chaudes. On dit que le couple qui tombe sur ce Pokémon connaîtra l’amour éternel."
POKEMON.tall = 0.6
POKEMON.weight = 8.7
POKEMON.hp = 122
POKEMON.type = "water"
POKEMON.species = "Pokémon Rendezvous"
POKEMON.defenses = {
    ["plant"] = false,
    ["electrik"] = false,
    ["steel"] = true,
    ["water"] = true,
    ["ice"] = true,
    ["fire"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

