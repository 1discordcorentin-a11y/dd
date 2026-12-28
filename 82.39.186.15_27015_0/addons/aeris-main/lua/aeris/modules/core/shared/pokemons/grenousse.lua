-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/grenousse.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "grenousse"
POKEMON.name = "Grenousse"
POKEMON.model = "models/aeris/pokemon/grenousse/grenousse.mdl"
POKEMON.description = "Sa poitrine et son dos sécrètent une mousse qui lui permet de subir moins de dégâts en amortissant le choc des attaques."
POKEMON.tall = 0.3
POKEMON.weight = 7.0
POKEMON.hp = 120
POKEMON.type = "water"
POKEMON.species = "Pokémon Crapobulle"
POKEMON.defenses = {
    ["plant"] = false,
    ["electrik"] = false,
    ["steel"] = true,
    ["water"] = true,
    ["ice"] = true,
    ["fire"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

