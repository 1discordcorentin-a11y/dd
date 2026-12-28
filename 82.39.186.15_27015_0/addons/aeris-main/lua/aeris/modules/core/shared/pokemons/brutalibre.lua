-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/brutalibre.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "brutalibre"
POKEMON.name = "Brutalibré"
POKEMON.model = "models/aeris/swsh/brutalibre.mdl"
POKEMON.description = "Malgré sa petite taille, son intelligence lui permet d’affronter sans trembler de grands Pokémon tels que les Mackogneur ou les Hariyama."
POKEMON.tall = 0.8
POKEMON.weight = 21.5
POKEMON.hp = 139
POKEMON.type = {"fight", "air"}
POKEMON.species = "Pokémon Catcheur"
POKEMON.defenses = {
    ["psychic"] = false,
    ["fairy"] = false,
    ["ice"] = false,
    ["air"] = false,
    ["ground"] = true,
    ["fight"] = true,
    ["insect"] = true,
    ["dark"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

