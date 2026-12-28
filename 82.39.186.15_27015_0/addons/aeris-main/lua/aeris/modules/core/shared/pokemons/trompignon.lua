-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/trompignon.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "trompignon"
POKEMON.name = "Trompignon"
POKEMON.model = "models/aeris/pokemon/trompignon/trompignon.mdl"
POKEMON.description = "Grâce à sa ressemblance mystérieuse avec une Poké Ball, il attire ses ennemis et relâche des spores empoisonnées."
POKEMON.tall = 0.2
POKEMON.weight = 1.0
POKEMON.hp = 134
POKEMON.type = {"plant", "poison"}
POKEMON.species = "Pokémon Champignon"
POKEMON.defenses = {
    ["ice"] = false,
    ["fire"] = false,
    ["air"] = false,
    ["psychic"] = false,
    ["fairy"] = true,
    ["fight"] = true,
    ["water"] = true,
    ["electrik"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

