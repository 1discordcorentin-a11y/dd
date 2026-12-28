-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/tadmorv.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "tadmorv"
POKEMON.name = "Tadmorv"
POKEMON.model = "models/aeris/pokemon/tadmorv/tadmorv.mdl"
POKEMON.description = "Il est né d’un torrent de boue exposé aux rayons X de la lune. Il vit dans les ordures."
POKEMON.tall = 0.9
POKEMON.weight = 30.0
POKEMON.hp = 140
POKEMON.type = "poison"
POKEMON.species = "Pokémon Dégueu"
POKEMON.defenses = {
    ["psychic"] = false,
    ["ground"] = false,
    ["poison"] = true,
    ["fairy"] = true,
    ["fight"] = true,
    ["insect"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

