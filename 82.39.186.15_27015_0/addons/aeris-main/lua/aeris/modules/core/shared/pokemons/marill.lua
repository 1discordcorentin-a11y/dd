-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/marill.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "marill"
POKEMON.name = "Marill"
POKEMON.model = "models/aeris/pokemon/marill/marill.mdl"
POKEMON.description = "Sa queue à l’extrémité remplie d’huile fait office de flotteur et lui permet de ne pas couler."
POKEMON.tall = 0.4
POKEMON.weight = 8.5
POKEMON.hp = 135
POKEMON.type = {"water", "fairy"}
POKEMON.species = "Pokémon Aquasouris"
POKEMON.defenses = {
    ["poison"] = false,
    ["electrik"] = false,
    ["plant"] = false,
    ["dragon"] = true,
    ["ice"] = true,
    ["fight"] = true,
    ["insect"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

