-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/banshitrouye.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "banshitrouye"
POKEMON.name = "Banshitrouye"
POKEMON.model = "models/aeris/swsh/banshitrouye.mdl"
POKEMON.description = "Les nuits de nouvelle lune, ce Pokémon erre dans les rues en chantant d’une voix lugubre. Ceux qui l’entendent sont maudits."
POKEMON.tall = 0.9
POKEMON.weight = 12.5
POKEMON.hp = 132
POKEMON.type = {"ghost", "plant"}
POKEMON.species = "Pokémon Citrouille"
POKEMON.defenses = {
    ["dark"] = false,
    ["ice"] = false,
    ["air"] = false,
    ["fire"] = false,
    ["fight"] = true,
    ["neutral"] = true,
    ["plant"] = true,
    ["water"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

