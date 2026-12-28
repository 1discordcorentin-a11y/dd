-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/rapasdepic.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "rapasdepic"
POKEMON.name = "Rapasdepic"
POKEMON.model = "models/aeris/pokemon/rapasdepic/rapasdepic.mdl"
POKEMON.description = "Il a assez d’énergie pour voler toute la journée avec ses grandes ailes. Il frappe de son bec acéré."
POKEMON.tall = 1.2
POKEMON.weight = 38.0
POKEMON.hp = 132
POKEMON.type = {"neutral", "air"}
POKEMON.species = "Pokémon Bec-Oiseau"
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

