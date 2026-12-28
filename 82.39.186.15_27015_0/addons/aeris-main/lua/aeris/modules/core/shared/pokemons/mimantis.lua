-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/mimantis.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "mimantis"
POKEMON.name = "Mimantis"
POKEMON.model = "models/aeris/pokemon/mimantis/mimantis.mdl"
POKEMON.description = "La journée, il passe son temps à flâner au soleil et à faire la sieste. Le soir venu, il part à la recherche d’un lieu plus sûr pour passer la nuit."
POKEMON.tall = 0.3
POKEMON.weight = 1.5
POKEMON.hp = 120
POKEMON.type = "plant"
POKEMON.species = "Pokémon Fauch’Herbe"
POKEMON.defenses = {
    ["poison"] = false,
    ["ice"] = false,
    ["insect"] = false,
    ["air"] = false,
    ["plant"] = true,
    ["water"] = true,
    ["ground"] = true,
    ["electrik"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

