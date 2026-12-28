-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/cadoizo.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "cadoizo"
POKEMON.name = "Cadoizo"
POKEMON.model = "models/aeris/swsh/cadoizo.mdl"
POKEMON.description = "Il dépose sa nourriture dans sa queue enroulée. Il l’offre souvent aux gens égarés en montagne."
POKEMON.tall = 0.9
POKEMON.weight = 16.0
POKEMON.hp = 122
POKEMON.type = {"ice", "air"}
POKEMON.species = "Pokémon Livraison"
POKEMON.defenses = {
    ["steel"] = false,
    ["electrik"] = false,
    ["fire"] = false,
    ["rock"] = false,
    ["ground"] = true,
    ["plant"] = true,
    ["insect"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

