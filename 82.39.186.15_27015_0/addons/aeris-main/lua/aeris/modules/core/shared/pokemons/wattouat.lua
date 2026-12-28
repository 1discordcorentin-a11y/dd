-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/wattouat.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "wattouat"
POKEMON.name = "Wattouat"
POKEMON.model = "models/aeris/pokemon/wattouat/wattouat.mdl"
POKEMON.description = "Sa laine fournie enfle lorsqu’il accumule de l’électricité statique. Son contact peut choquer."
POKEMON.tall = 0.6
POKEMON.weight = 7.8
POKEMON.hp = 128
POKEMON.type = "electrik"
POKEMON.species = "Pokémon Laine"
POKEMON.defenses = {
    ["ground"] = false,
    ["steel"] = true,
    ["electrik"] = true,
    ["air"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

