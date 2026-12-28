-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/sepiatop.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "sepiatop"
POKEMON.name = "Sepiatop"
POKEMON.model = "models/aeris/swsh/sepiatop.mdl"
POKEMON.description = "Éblouis par les points lumineux qui clignotent sur son corps, les ennemis perdent toute envie de se battre."
POKEMON.tall = 0.4
POKEMON.weight = 3.5
POKEMON.hp = 126
POKEMON.type = {"dark", "psychic"}
POKEMON.species = "Pokémon Rotation"
POKEMON.defenses = {
    ["insect"] = false,
    ["fairy"] = false,
    ["psychic"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

