-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/jungko.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "jungko"
POKEMON.name = "Jungko"
POKEMON.model = "models/aeris/pokemon/jungko/jungko.mdl"
POKEMON.description = "Les feuilles sur ses bras peuvent trancher des troncs épais. C’est le meilleur combattant des jungles."
POKEMON.tall = 1.7
POKEMON.weight = 52.2
POKEMON.hp = 135
POKEMON.type = "plant"
POKEMON.species = "Pokémon Forêt"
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

