-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/lainergie.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "lainergie"
POKEMON.name = "Lainergie"
POKEMON.model = "models/aeris/pokemon/lainergie/lainergie.mdl"
POKEMON.description = "Sa queue s’allume lorsque sa laine se charge d’électricité. Il projette des poils électrifiés."
POKEMON.tall = 0.8
POKEMON.weight = 13.3
POKEMON.hp = 135
POKEMON.type = "electrik"
POKEMON.species = "Pokémon Laine"
POKEMON.defenses = {
    ["ground"] = false,
    ["steel"] = true,
    ["electrik"] = true,
    ["air"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

