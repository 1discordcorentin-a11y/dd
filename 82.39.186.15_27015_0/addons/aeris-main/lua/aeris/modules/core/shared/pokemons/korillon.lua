-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/korillon.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "korillon"
POKEMON.name = "Korillon"
POKEMON.model = "models/aeris/pokemon/korillon/korillon.mdl"
POKEMON.description = "Quand il sautille, l’orbe qu’il a dans la bouche s’agite et tinte comme une cloche."
POKEMON.tall = 0.2
POKEMON.weight = 0.6
POKEMON.hp = 122
POKEMON.type = "psychic"
POKEMON.species = "Pokémon Clochette"
POKEMON.defenses = {
    ["insect"] = false,
    ["dark"] = false,
    ["ghost"] = false,
    ["fight"] = true,
    ["psychic"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

