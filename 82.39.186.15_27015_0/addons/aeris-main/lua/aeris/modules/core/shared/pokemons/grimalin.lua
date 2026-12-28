-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/grimalin.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "grimalin"
POKEMON.name = "Grimalin"
POKEMON.model = "models/aeris/swsh/grimalin.mdl"
POKEMON.description = "Pour se refaire une santé, il hume l’énergie négative que les humains et les Pokémon dégagent quand ils sont irrités."
POKEMON.tall = 0.4
POKEMON.weight = 5.5
POKEMON.hp = 122
POKEMON.type = {"dark", "fairy"}
POKEMON.species = "Pokémon Malin"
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

