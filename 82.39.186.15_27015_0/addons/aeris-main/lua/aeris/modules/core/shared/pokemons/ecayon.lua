-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/ecayon.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "ecayon"
POKEMON.name = "Écayon"
POKEMON.model = "models/aeris/pokemon/ecayon/ecayon.mdl"
POKEMON.description = "La ligne qui fait le tour de son corps stocke l’énergie solaire et brille dans la nuit."
POKEMON.tall = 0.4
POKEMON.weight = 7.0
POKEMON.hp = 124
POKEMON.type = "water"
POKEMON.species = "Pokémon Poisson Ailé"
POKEMON.defenses = {
    ["plant"] = false,
    ["electrik"] = false,
    ["steel"] = true,
    ["water"] = true,
    ["ice"] = true,
    ["fire"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

