-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/excelangue.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "excelangue"
POKEMON.name = "Excelangue"
POKEMON.model = "models/aeris/pokemon/excelangue/excelangue.mdl"
POKEMON.description = "Quand il déploie sa langue de près de deux mètres, sa queue s’agite. Elles seraient reliées entre elles."
POKEMON.tall = 1.2
POKEMON.weight = 65.5
POKEMON.hp = 145
POKEMON.type = "neutral"
POKEMON.species = "Pokémon Lécheur"
POKEMON.defenses = {
    ["fight"] = false,
    ["ghost"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

