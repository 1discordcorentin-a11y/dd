-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/bekaglacon.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "bekaglacon"
POKEMON.name = "Bekaglaçon"
POKEMON.model = "models/aeris/swsh/bekaglacon.mdl"
POKEMON.description = "Originaire d’une contrée polaire, ce Pokémon a débarqué dans la région ballotté par les flots. Il garde toujours la tête froide."
POKEMON.tall = 1.4
POKEMON.weight = 89.0
POKEMON.hp = 138
POKEMON.type = "ice"
POKEMON.species = "Pokémon Pingouin"
POKEMON.defenses = {
    ["fight"] = false,
    ["steel"] = false,
    ["fire"] = false,
    ["rock"] = false,
    ["ice"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

