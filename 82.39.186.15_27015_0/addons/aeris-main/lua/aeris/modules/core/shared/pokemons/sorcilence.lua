-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/sorcilence.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "sorcilence"
POKEMON.name = "Sorcilence"
POKEMON.model = "models/aeris/swsh/sorcilence.mdl"
POKEMON.description = "Il éloigne les autres êtres vivants en émettant des ondes psychiques pouvant donner des maux de tête épouvantables."
POKEMON.tall = 2.1
POKEMON.weight = 5.1
POKEMON.hp = 128
POKEMON.type = {"psychic", "fairy"}
POKEMON.species = "Pokémon Silencieux"
POKEMON.defenses = {
    ["steel"] = false,
    ["poison"] = false,
    ["ghost"] = false,
    ["dragon"] = true,
    ["fight"] = true,
    ["psychic"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

