-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/pharamp.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "pharamp"
POKEMON.name = "Pharamp"
POKEMON.model = "models/aeris/pokemon/pharamp/pharamp.mdl"
POKEMON.description = "Le bout de sa queue brille avec intensité. Jadis, on s’en servait pour envoyer des signaux."
POKEMON.tall = 1.4
POKEMON.weight = 61.5
POKEMON.hp = 145
POKEMON.type = "electrik"
POKEMON.species = "Pokémon Lumière"
POKEMON.defenses = {
    ["ground"] = false,
    ["steel"] = true,
    ["electrik"] = true,
    ["air"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

