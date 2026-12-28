-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/minisange.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "minisange"
POKEMON.name = "Minisange"
POKEMON.model = "models/aeris/swsh/minisange.mdl"
POKEMON.description = "Ce Pokémon brave affronte même les adversaires les plus redoutables. Il devient plus fort à mesure qu’il subit les contre-attaques."
POKEMON.tall = 0.2
POKEMON.weight = 1.8
POKEMON.hp = 119
POKEMON.type = "air"
POKEMON.species = "Pokémon Minoiseau"
POKEMON.defenses = {
    ["ice"] = false,
    ["electrik"] = false,
    ["rock"] = false,
    ["ground"] = true,
    ["fight"] = true,
    ["insect"] = true,
    ["plant"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

