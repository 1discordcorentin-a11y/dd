-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/debugant.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "debugant"
POKEMON.name = "Debugant"
POKEMON.model = "models/aeris/swsh/debugant.mdl"
POKEMON.description = "Il est réputé pour sa combativité. Il se blesse toujours en défiant des ennemis plus grands."
POKEMON.tall = 0.7
POKEMON.weight = 21.0
POKEMON.hp = 118
POKEMON.type = "fight"
POKEMON.species = "Pokémon Bagarreur"
POKEMON.defenses = {
    ["psychic"] = false,
    ["air"] = false,
    ["fairy"] = false,
    ["insect"] = true,
    ["dark"] = true,
    ["rock"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

