-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/magireve.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "magireve"
POKEMON.name = "Magirêve"
POKEMON.model = "models/aeris/pokemon/magireve/magireve.mdl"
POKEMON.description = "Pareil à une incantation magique, son cri n’est que très rarement source de joie."
POKEMON.tall = 0.9
POKEMON.weight = 4.4
POKEMON.hp = 130
POKEMON.type = "ghost"
POKEMON.species = "Pokémon Magique"
POKEMON.defenses = {
    ["dark"] = false,
    ["ghost"] = false,
    ["fight"] = true,
    ["neutral"] = true,
    ["poison"] = true,
    ["insect"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

