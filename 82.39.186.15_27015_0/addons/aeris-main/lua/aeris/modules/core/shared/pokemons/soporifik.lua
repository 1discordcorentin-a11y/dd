-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/soporifik.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "soporifik"
POKEMON.name = "Soporifik"
POKEMON.model = "models/aeris/pokemon/soporifik/soporifik.mdl"
POKEMON.description = "Son grand nez lui permet de lire les rêves d’autrui. Il adore les songes amusants."
POKEMON.tall = 1.0
POKEMON.weight = 32.4
POKEMON.hp = 130
POKEMON.type = "psychic"
POKEMON.species = "Pokémon Hypnose"
POKEMON.defenses = {
    ["insect"] = false,
    ["dark"] = false,
    ["ghost"] = false,
    ["fight"] = true,
    ["psychic"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

