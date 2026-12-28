-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/couaneton.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "couaneton"
POKEMON.name = "Couaneton"
POKEMON.model = "models/aeris/pokemon/couaneton/couaneton.mdl"
POKEMON.description = "Un Pokémon Oiseau doué pour la plongée. Il nage sous l’eau à la recherche de sphaigne, son plat préféré."
POKEMON.tall = 0.5
POKEMON.weight = 5.5
POKEMON.hp = 131
POKEMON.type = {"water", "air"}
POKEMON.species = "Pokémon Oiseaudo"
POKEMON.defenses = {
    ["electrik"] = false,
    ["rock"] = false,
    ["ground"] = true,
    ["fight"] = true,
    ["water"] = true,
    ["insect"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

