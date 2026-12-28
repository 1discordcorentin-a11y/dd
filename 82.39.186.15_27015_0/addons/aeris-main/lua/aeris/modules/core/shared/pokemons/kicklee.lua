-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/kicklee.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "kicklee"
POKEMON.name = "Kicklee"
POKEMON.model = "models/aeris/swsh/kicklee.mdl"
POKEMON.description = "Ses pattes élastiques s’allongent, ce qui ne manque jamais de surprendre au premier combat."
POKEMON.tall = 1.5
POKEMON.weight = 49.8
POKEMON.hp = 125
POKEMON.type = "fight"
POKEMON.species = "Pokémon Latteur"
POKEMON.defenses = {
    ["psychic"] = false,
    ["air"] = false,
    ["fairy"] = false,
    ["insect"] = true,
    ["dark"] = true,
    ["rock"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

