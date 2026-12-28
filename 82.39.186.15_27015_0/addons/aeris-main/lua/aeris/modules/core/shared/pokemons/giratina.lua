-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/giratina.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "giratina"
POKEMON.name = "Giratina"
POKEMON.model = "models/aeris/pokemon/giratina/giratina.mdl"
POKEMON.description = "Sa grande violence lui a valu d’être banni. Il observe les hommes en silence depuis le Monde Distorsion."
POKEMON.tall = 4.5
POKEMON.weight = 750.0
POKEMON.hp = 175
POKEMON.type = {"ghost", "dragon"}
POKEMON.species = "Pokémon Renégat"
POKEMON.defenses = {
    ["ice"] = false,
    ["ghost"] = false,
    ["dragon"] = false,
    ["dark"] = false,
    ["fight"] = true,
    ["neutral"] = true,
    ["poison"] = true,
    ["insect"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

