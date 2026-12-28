-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/lamantine.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "lamantine"
POKEMON.name = "Lamantine"
POKEMON.model = "models/aeris/pokemon/lamantine/lamantine.mdl"
POKEMON.description = "Son corps est couvert d’un grand manteau blanc qui, dans la neige, le dissimule aux yeux des prédateurs."
POKEMON.tall = 1.7
POKEMON.weight = 120.0
POKEMON.hp = 145
POKEMON.type = {"water", "ice"}
POKEMON.species = "Pokémon Otarie"
POKEMON.defenses = {
    ["plant"] = false,
    ["fight"] = false,
    ["electrik"] = false,
    ["rock"] = false,
    ["ice"] = true,
    ["water"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

