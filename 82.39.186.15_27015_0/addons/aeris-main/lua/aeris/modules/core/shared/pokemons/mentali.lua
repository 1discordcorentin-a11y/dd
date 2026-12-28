-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/mentali.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "mentali"
POKEMON.name = "Mentali"
POKEMON.model = "models/aeris/swsh/mentali.mdl"
POKEMON.description = "Sa fourrure est si sensible qu’il peut détecter les vibrations de l’air et prédire le temps qu’il fera."
POKEMON.tall = 0.9
POKEMON.weight = 26.5
POKEMON.hp = 132
POKEMON.type = "psychic"
POKEMON.species = "Pokémon Soleil"
POKEMON.defenses = {
    ["insect"] = false,
    ["dark"] = false,
    ["ghost"] = false,
    ["fight"] = true,
    ["psychic"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

