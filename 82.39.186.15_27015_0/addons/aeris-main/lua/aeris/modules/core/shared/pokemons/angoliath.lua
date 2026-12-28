-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/angoliath.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "angoliath"
POKEMON.name = "Angoliath"
POKEMON.model = "models/aeris/swsh/angoliath.mdl"
POKEMON.description = "Il enroule ses cheveux autour de son corps pour augmenter sa masse musculaire, ce qui lui donne assez de force pour enserrer un Mackogneur."
POKEMON.tall = 1.5
POKEMON.weight = 61.0
POKEMON.hp = 148
POKEMON.type = {"dark", "fairy"}
POKEMON.species = "Pokémon Gonflette"
POKEMON.defenses = {
    ["steel"] = false,
    ["poison"] = false,
    ["fairy"] = false,
    ["dragon"] = true,
    ["psychic"] = true,
    ["dark"] = true,
    ["ghost"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

