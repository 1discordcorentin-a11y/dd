-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/floramantis.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "floramantis"
POKEMON.name = "Floramantis"
POKEMON.model = "models/aeris/pokemon/floramantis/floramantis.mdl"
POKEMON.description = "Préserver ses couleurs éclatantes requiert un travail titanesque. On trouve tout de même des gens assez fous pour s’y atteler."
POKEMON.tall = 0.9
POKEMON.weight = 18.5
POKEMON.hp = 135
POKEMON.type = "plant"
POKEMON.species = "Pokémon Fauch’Fleur"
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

