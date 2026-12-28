-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/kranidos.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "kranidos"
POKEMON.name = "Kranidos"
POKEMON.model = "models/aeris/pokemon/kranidos/kranidos.mdl"
POKEMON.description = "Il vivait dans la jungle il y a 100 millions d’années. Il abat un arbre d’un coup de tête."
POKEMON.tall = 0.9
POKEMON.weight = 31.5
POKEMON.hp = 134
POKEMON.type = "rock"
POKEMON.species = "Pokémon Coud’Boule"
POKEMON.defenses = {
    ["fight"] = false,
    ["water"] = false,
    ["ground"] = false,
    ["steel"] = false,
    ["neutral"] = true,
    ["poison"] = true,
    ["air"] = true,
    ["fire"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

