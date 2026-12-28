-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/germignon.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "germignon"
POKEMON.name = "Germignon"
POKEMON.model = "models/aeris/pokemon/germignon/germignon.mdl"
POKEMON.description = "Il jauge la température et l’humidité grâce à la feuille sur sa tête. Il raffole des bains de soleil."
POKEMON.tall = 0.9
POKEMON.weight = 6.4
POKEMON.hp = 122
POKEMON.type = "plant"
POKEMON.species = "Pokémon Feuille"
POKEMON.defenses = {
    ["poison"] = false,
    ["ice"] = false,
    ["insect"] = false,
    ["air"] = false,
    ["plant"] = true,
    ["water"] = true,
    ["ground"] = true,
    ["electrik"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

