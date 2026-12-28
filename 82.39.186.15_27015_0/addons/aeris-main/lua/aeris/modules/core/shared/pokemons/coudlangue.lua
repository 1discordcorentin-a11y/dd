-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/coudlangue.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "coudlangue"
POKEMON.name = "Coudlangue"
POKEMON.model = "models/aeris/pokemon/coudlangue/coudlangue.mdl"
POKEMON.description = "Sa longue langue est couverte en permanence d’une épaisse couche de bave anesthésiante."
POKEMON.tall = 1.7
POKEMON.weight = 140.0
POKEMON.hp = 155
POKEMON.type = "neutral"
POKEMON.species = "Pokémon Lécheur"
POKEMON.defenses = {
    ["fight"] = false,
    ["ghost"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

