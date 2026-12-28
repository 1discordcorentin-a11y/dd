-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/roucoups.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "roucoups"
POKEMON.name = "Roucoups"
POKEMON.model = "models/aeris/pokemon/roucoups/roucoups.mdl"
POKEMON.description = "Il survole son vaste territoire en quête d’une proie avant de fondre sur elle toutes griffes en avant."
POKEMON.tall = 1.1
POKEMON.weight = 30.0
POKEMON.hp = 132
POKEMON.type = {"neutral", "air"}
POKEMON.species = "Pokémon Oiseau"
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

