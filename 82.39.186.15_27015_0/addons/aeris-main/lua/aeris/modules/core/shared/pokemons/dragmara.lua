-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/dragmara.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "dragmara"
POKEMON.name = "Dragmara"
POKEMON.model = "models/aeris/pokemon/dragmara/dragmara.mdl"
POKEMON.description = "Les cristaux qui parsèment son corps lui permettent de piéger ses ennemis dans la glace en émettant de l’air refroidi à -150 °C."
POKEMON.tall = 2.7
POKEMON.weight = 225.0
POKEMON.hp = 162
POKEMON.type = {"rock", "ice"}
POKEMON.species = "Pokémon Toundra"
POKEMON.defenses = {
    ["fight"] = false,
    ["water"] = false,
    ["ground"] = false,
    ["steel"] = false,
    ["ice"] = true,
    ["neutral"] = true,
    ["poison"] = true,
    ["air"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

