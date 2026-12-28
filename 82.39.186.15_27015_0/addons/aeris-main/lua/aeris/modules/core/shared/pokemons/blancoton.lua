-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/blancoton.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "blancoton"
POKEMON.name = "Blancoton"
POKEMON.model = "models/aeris/swsh/blancoton.mdl"
POKEMON.description = "Les graines de son duvet sont remplies de nutriments. Elles sont emportées par le vent et redonnent vitalité aux plantes et aux Pokémon."
POKEMON.tall = 0.5
POKEMON.weight = 2.5
POKEMON.hp = 130
POKEMON.type = "plant"
POKEMON.species = "Pokémon Chef-Coton"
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

