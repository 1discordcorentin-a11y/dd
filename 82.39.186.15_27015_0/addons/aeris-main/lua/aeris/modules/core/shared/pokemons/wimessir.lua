-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/wimessir.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "wimessir"
POKEMON.name = "Wimessir"
POKEMON.model = "models/aeris/swsh/wimessir.mdl"
POKEMON.description = "Il peut sentir les émotions d’autrui avec ses cornes. Le mâle reste aux côtés de son Dresseur pour s’occuper de lui, à l’image d’un domestique."
POKEMON.tall = 0.9
POKEMON.weight = 28.0
POKEMON.hp = 130
POKEMON.type = {"psychic", "neutral"}
POKEMON.species = "Pokémon Émotion"
POKEMON.defenses = {
    ["dark"] = false,
    ["insect"] = false,
    ["ghost"] = true,
    ["psychic"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

