-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/miamiasme.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "miamiasme"
POKEMON.name = "Miamiasme"
POKEMON.model = "models/aeris/swsh/miamiasme.mdl"
POKEMON.description = "Il aime les endroits mal tenus. Le gaz qu’il rote endort pendant une semaine."
POKEMON.tall = 0.6
POKEMON.weight = 31.0
POKEMON.hp = 125
POKEMON.type = "poison"
POKEMON.species = "Pokémon Sac Poubelle"
POKEMON.defenses = {
    ["psychic"] = false,
    ["ground"] = false,
    ["poison"] = true,
    ["fairy"] = true,
    ["fight"] = true,
    ["insect"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

