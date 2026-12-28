-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/balignon.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "balignon"
POKEMON.name = "Balignon"
POKEMON.model = "models/aeris/pokemon/balignon/balignon.mdl"
POKEMON.description = "Le sommet de sa tête libère des spores empoisonnées. Il est dangereux de les inhaler."
POKEMON.tall = 0.4
POKEMON.weight = 4.5
POKEMON.hp = 130
POKEMON.type = "plant"
POKEMON.species = "Pokémon Champignon"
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

