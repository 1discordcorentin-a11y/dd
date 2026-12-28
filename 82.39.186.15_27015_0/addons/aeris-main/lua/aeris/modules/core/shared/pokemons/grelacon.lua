-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/grelacon.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "grelacon"
POKEMON.name = "Grelaçon"
POKEMON.model = "models/aeris/swsh/grelacon.mdl"
POKEMON.description = "La glace qui couvre son corps bloque les attaques ennemies. Si elle se fissure, il la reconstitue immédiatement en soufflant de l’air glacé."
POKEMON.tall = 1.0
POKEMON.weight = 99.5
POKEMON.hp = 128
POKEMON.type = "ice"
POKEMON.species = "Pokémon Glaçon"
POKEMON.defenses = {
    ["fight"] = false,
    ["steel"] = false,
    ["fire"] = false,
    ["rock"] = false,
    ["ice"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

