-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/kapoera.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "kapoera"
POKEMON.name = "Kapoera"
POKEMON.model = "models/aeris/swsh/kapoera.mdl"
POKEMON.description = "Il combat en tournoyant comme une toupie. La force centrifuge décuple sa puissance destructrice."
POKEMON.tall = 1.4
POKEMON.weight = 48.0
POKEMON.hp = 125
POKEMON.type = "fight"
POKEMON.species = "Pokémon Poirier"
POKEMON.defenses = {
    ["psychic"] = false,
    ["air"] = false,
    ["fairy"] = false,
    ["insect"] = true,
    ["dark"] = true,
    ["rock"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

